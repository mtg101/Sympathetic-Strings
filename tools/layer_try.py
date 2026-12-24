#!/usr/bin/env python3
"""A theme made a layer at a time (plan.md, themes with three real parts): does each part come back its own track?

Splitting a finished theme can't promise a part you notice (Russell, 25 Dec 2026: some stems were nearly empty, even
when the asking named three layers). ACE-Step 1.5's "lego" mode makes one named instrument track in the context of
existing audio, on its base model only, in its own code (not ComfyUI). The five test themes (theme_try.py's stars,
moods, tempos and keys; seeds from theme_try's 7, one per part), each made in three steps on the base model:
  1. the bass line, from words alone (text to music, asked for a bass and nothing else);
  2. the percussion, by lego onto the bass;
  3. the melody (an instrument in the theme's mood), by lego onto the bass and percussion together.
Measured: each step's time; whether lego hands back the new track alone or mixed with what it was given (how much
of the source is in the answer); each part's share of the whole theme's energy; and whether the five are told apart
(theme_try.py's fingerprints: every pair further apart than a theme from itself).
Written where the try-out pages play it (reports/theme_try/<label>/, the parts as "stems"), so each layer can be
switched off and on by ear.

    <ACE-Step>/.venv/Scripts/python tools/layer_try.py [--label lego-5] [--only 2] [--steps 32] [--seconds 45]

Needs ACE-Step 1.5's own code and its base model (toolchain.md); the folder is in tools/acestep_path.txt (this PC's own).
"""
import argparse
import json
import sys
import time
from pathlib import Path

import numpy as np
import soundfile as sf

ROOT = Path(__file__).resolve().parent.parent
ACE = Path((ROOT / "tools" / "acestep_path.txt").read_text(encoding="utf-8").strip())
sys.path.insert(0, str(ACE))
from acestep.handler import AceStepHandler  # noqa: E402
from acestep.inference import GenerationConfig, GenerationParams, generate_music  # noqa: E402

import theme_try as tt  # noqa: E402  (the five stars' names, tempos and keys; the fingerprints)

OUT = ROOT / "reports" / "theme_try"
# For each test theme (theme_try.THEMES, in order): its three parts as (the part in the game, how it's made, the track
# named to lego, the words). The bass first, from words alone; then the percussion and the melody added on.
LAYERS = [
    [("low", "text2music", "bass", "solo deep cello and double bass line only, slow and mournful, no other instruments, instrumental"),
     ("high", "lego", "percussion", "slow soft frame drum and brushed cymbal, mournful"),
     ("middle", "lego", "strings", "lead melody on lonely strings and glass harmonica, slow and mournful")],
    [("low", "text2music", "bass", "solo driving bass guitar and low brass bass line only, heroic, no other instruments, instrumental"),
     ("high", "lego", "drums", "marching snare, timpani and crash cymbals, triumphant"),
     ("middle", "lego", "brass", "lead melody on bright trumpets, a heroic fanfare, triumphant")],
    [("low", "text2music", "bass", "solo upright bass line only, walking and warm, gentle and hopeful, no other instruments, instrumental"),
     ("high", "lego", "percussion", "light hand percussion, shaker and brushed drums, gentle and hopeful"),
     ("middle", "lego", "woodwinds", "lead melody on flute, singing and clear, gentle and hopeful")],
    [("low", "text2music", "bass", "solo pulsing dark synth bass line only, tense, no other instruments, instrumental"),
     ("high", "lego", "drums", "ticking electronic drums and hi-hats like a heartbeat, tense"),
     ("middle", "lego", "synth", "lead melody on a cold synth lead, tense suspense")],
    [("low", "text2music", "bass", "solo low sub bass drone and slow bass line only, cold and eerie, no other instruments, instrumental"),
     ("high", "lego", "percussion", "sparse soft ticking percussion and rimshots, cold and eerie"),
     ("middle", "lego", "keyboard", "lead melody on a music box, cold and fragile, eerie")],
]


def load(path: Path) -> tuple:
    wav, rate = sf.read(str(path), always_2d=True)
    return wav.T.astype(np.float32), rate


def fit(wav: np.ndarray, length: int) -> np.ndarray:
    return wav[:, :length] if wav.shape[1] >= length else np.pad(wav, ((0, 0), (0, length - wav.shape[1])))


def source_in_answer(src: np.ndarray, out: np.ndarray) -> float:
    """How much of the source is in the answer: the share of the answer's energy the source explains (0 alone, 1 all source)."""
    n = min(src.shape[1], out.shape[1])
    s, o = src[:, :n].ravel(), out[:, :n].ravel()
    if not s.any():
        return 0.0
    gain = float(np.dot(o, s) / np.dot(s, s))
    return max(0.0, float(1 - np.sum((o - gain * s) ** 2) / (np.sum(o ** 2) + 1e-9)))


def make(dit, layer: tuple, src: Path, seed: int, steps: int, seconds: float, folder: Path, bpm: int, key: str) -> tuple:
    part, task, track, words = layer
    params = GenerationParams(task_type=task, caption=words, lyrics="[Instrumental]", instrumental=True, bpm=bpm, keyscale=key,
                              timesignature="4", duration=seconds, inference_steps=steps, guidance_scale=7.0, seed=seed, thinking=False,
                              use_cot_metas=False, use_cot_caption=False, use_cot_language=False)
    if task == "lego":
        params.src_audio = str(src)
        params.instruction = "Generate the %s track based on the audio context:" % track
        params.repainting_start, params.repainting_end = 0.0, -1
    config = GenerationConfig(batch_size=1, use_random_seed=False, seeds=[seed], audio_format="flac")
    t0 = time.time()
    result = generate_music(dit, None, params, config, save_dir=str(folder / "raw"))
    secs = time.time() - t0
    if not result.success:
        raise RuntimeError("%s: %s" % (track, result.error))
    return Path(result.audios[0]["path"]), secs


def one_theme(dit, n: int, a, folder: Path) -> tuple:
    """Theme n made part by part: (its parts' sounds, its rows, the rate)."""
    about, _, bpm, key = tt.THEMES[n]
    rows, layers, rate, mix_path = [], {}, None, None
    for k, layer in enumerate(LAYERS[n]):
        part, task, track, words = layer
        path, secs = make(dit, layer, mix_path, a.seed + n * 10 + k, a.steps, a.seconds, folder, bpm, key)
        wav, rate = load(path)
        wav = fit(wav, int(a.seconds * rate))
        row = {"theme": n, "part": part, "made_by": task, "track": track, "words": words, "seconds": round(secs, 1)}
        if mix_path is not None:  # did lego hand back the new track alone, or mixed with what it was given?
            src, _ = load(mix_path)
            row["source_in_answer"] = round(source_in_answer(fit(src, wav.shape[1]), wav), 3)
            if row["source_in_answer"] > 0.2:  # lego handed back what it was given mixed in: summing the parts would count it twice
                print("WARNING: theme %d's %s came back with %.0f%% of its source in it" % (n, track, row["source_in_answer"] * 100), flush=True)
        layers[part] = wav
        # the next part builds on everything so far, mixed by code (so each part stays its own track)
        mix = sum(layers.values())
        mix_path = folder / "raw" / ("so_far_%d_%d.wav" % (n, k))
        sf.write(str(mix_path), (mix / max(1.0, float(np.abs(mix).max()))).T, rate)
        rows.append(row)
        print("theme %d (%s) %s (%s, %s): %.1f s%s" % (n, about, part, task, track, secs,
              "; source in the answer %.2f" % row["source_in_answer"] if "source_in_answer" in row else ""), flush=True)
    whole = sum(layers.values())
    peak = max(1.0, float(np.abs(whole).max()))
    sf.write(str(folder / ("theme_%d.flac" % n)), (whole / peak).T, rate)
    total = float((whole ** 2).sum())
    for row in rows:
        sf.write(str(folder / "parts" / ("stems_%s_%d.wav" % (row["part"], n))), (layers[row["part"]] / peak).T, rate)
        row["energy_share"] = round(float((layers[row["part"]] ** 2).sum()) / (total + 1e-9), 3)
    return rows


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--label", default="lego-5")
    ap.add_argument("--only", type=int, default=None, help="just this theme (0 to 4)")
    ap.add_argument("--steps", type=int, default=32, help="the base model's steps (its docs: 32 to 64)")
    ap.add_argument("--seconds", type=float, default=45.0)
    ap.add_argument("--seed", type=int, default=7)  # theme_try's
    a = ap.parse_args()
    folder = OUT / a.label
    (folder / "parts").mkdir(parents=True, exist_ok=True)
    (folder / "raw").mkdir(exist_ok=True)
    which = [a.only] if a.only is not None else list(range(len(tt.THEMES)))

    t0 = time.time()
    dit = AceStepHandler()
    status, ok = dit.initialize_service(project_root=str(ACE), config_path="acestep-v15-base", device="cuda")
    if not ok:
        raise SystemExit("ACE-Step's base model didn't load: %s" % status)
    load_s = time.time() - t0
    print("base model loaded in %.1f s" % load_s, flush=True)

    rows = []
    for n in which:
        rows += one_theme(dit, n, a, folder)
    # told apart? (theme_try's fingerprints, on the whole themes; theme numbers as in the folder)
    wavs = {n: tt.load(folder / ("theme_%d.flac" % n)) for n in which}
    prints = {n: tt.fingerprint(w) for n, w in wavs.items()}
    halves = [tt.distance(tt.fingerprint(w[:, :w.shape[1] // 2]), tt.fingerprint(w[:, w.shape[1] // 2:])) for w in wavs.values()]
    pairs = {"%d-%d" % (i, j): round(tt.distance(prints[i], prints[j]), 4) for i in which for j in which if i < j}
    quietest = [min((r["energy_share"], r["part"]) for r in rows if r["theme"] == n) for n in which]
    report = {"themes": [tt.THEMES[n][0] if n in which else tt.THEMES[n][0] + " (not made in this run)" for n in range(max(which) + 1)],
              "methods": ["stems"], "measured": ["energy_share"],
              "load_s": round(load_s, 1), "steps": a.steps, "seed": a.seed, "layers": rows,
              # harmony, rhythm and margin aren't measured here (None); the page shows only what's measured
              "parts": {"stems": [{"theme": r["theme"], "part": r["part"], "energy_share": r["energy_share"], "harmony": None, "rhythm": None,
                                   "margin_over_other_themes": None} for r in rows]},
              "apart": {"pairs": pairs, "own_halves": [round(h, 4) for h in halves],
                        "closest_pair": min(pairs.values()) if pairs else 0, "furthest_halves": round(max(halves), 4)},
              "quietest": {"stems": [{"share": sh, "part": pt} for sh, pt in quietest]}}
    (folder / "report.json").write_text(json.dumps(report, indent=1), encoding="utf-8")
    lines = ["# Themes made a part at a time (ACE-Step 1.5 base, lego)", "",
             "%.0f s each, %d steps; the base model loaded in %.1f s; %.1f s a part on average." % (
                 a.seconds, a.steps, load_s, sum(r["seconds"] for r in rows) / len(rows)), "",
             "| Theme | Part | Made by | Track | Time | Source in the answer | Share of the theme |", "|---|---|---|---|---|---|---|"]
    lines += ["| %d | %s | %s | %s | %.1f s | %s | %.1f%% |" % (r["theme"], r["part"], r["made_by"], r["track"], r["seconds"],
                                                              "%.2f" % r["source_in_answer"] if "source_in_answer" in r else "-",
                                                              r["energy_share"] * 100) for r in rows]
    lines += ["", "Source in the answer: how much of what lego was given comes back in its answer (0: the new track alone; 1: all source).",
              "Share of the theme: as code mixed the parts, each at the level it came out; the game sets each part's level itself."]
    if pairs:
        told = report["apart"]["closest_pair"] > report["apart"]["furthest_halves"]
        lines += ["", "**Told apart?** The closest two themes are %.3f apart; a theme differs from itself (half against half) by at most %.3f: %s." % (
            report["apart"]["closest_pair"], report["apart"]["furthest_halves"], "told apart by the numbers" if told else "not told apart by the numbers"),
            "", "| Pair | Distance |", "|---|---|"] + ["| %s | %.3f |" % kv for kv in pairs.items()]
    lines += ["", "Themes: " + "; ".join("%d: %s" % (n, tt.THEMES[n][0]) for n in which)]
    (folder / "report.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
