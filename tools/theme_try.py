#!/usr/bin/env python3
"""Themes: can they be told apart, and is a part recognisable coming back? (plan.md, the overnight try-outs)

Five themes on ACE-Step 1.5 (through ComfyUI, as tools/jump_try.py makes one), from five different stars and moods,
each split into low, middle and high parts two ways (the concept's "Themes"):
  - filters: below 200 Hz, 200 Hz to 2 kHz, above 2 kHz (code alone, costs nothing);
  - Demucs stems (htdemucs, on the card): bass as the low part, drums as the high, the rest (other and vocals) the middle.

Measured, without ears (the ears are Russell's: the files are left for him, with a listening guide):
  - how alike the themes are: each theme's fingerprint (its loudness in 24 bands from low to high, how much that
    moves, and its harmony: the 12 notes' share) compared between themes, against each theme's own two halves
    compared with each other. Told apart if two themes are further apart than a theme is from itself.
  - what each part carries: its share of the theme's energy; its harmony against the whole theme's, moment by
    moment (does it carry the chords?); its rhythm against the whole's (do its hits land with the whole's?); and
    whether its harmony and rhythm pick out its own theme from the five (a part that sounds like any theme
    isn't one you'd recognise).

The descriptions stand in for the AI's (the star and mood are code's dice; the words will be the storyteller's):
what's measured is the music model, not the asking.

    .venv-audio/Scripts/python tools/theme_try.py [--label NAME] [--skip-make] [--seconds 45] [--layers]
        -> reports/theme_try/<label>/: theme_<n>.flac, parts/<method>_<part>_<n>.wav, report.md, report.json

Needs ComfyUI with ACE-Step 1.5's files (toolchain.md) and .venv-audio (numpy, scipy, soundfile, torch, demucs).
Starts ComfyUI with no window if it isn't running, and stops what it started before Demucs takes the card.
"""
import argparse
import json
import sys
import time
from pathlib import Path

import numpy as np
import soundfile as sf
from scipy import signal

sys.path.insert(0, str(Path(__file__).resolve().parent))
import jump_try as jt  # noqa: E402  (ComfyUI's start and ACE-Step's recipe, as the jump timing ran them)

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "reports" / "theme_try"
RATE = 44100  # Demucs's rate; every theme is brought to it
THEMES = [
    ("A dim red dwarf; mournful", "ambient space music, slow, mournful, deep strings and a lonely glass harmonica over a low drone, instrumental", 70, "D minor"),
    ("A blue giant; triumphant", "bright brass fanfare, soaring strings, timpani, heroic space adventure, instrumental", 120, "C major"),
    ("A yellow star with a living world; hopeful", "warm acoustic guitar, flute, soft piano, gentle and hopeful, instrumental", 95, "G major"),
    ("A pulsar; tense, a heartbeat", "tense electronic pulse, ticking percussion, dark synth bass, suspense, instrumental", 128, "F# minor"),
    ("A white dwarf, cold; eerie", "eerie ambient, music box, choir pads, lots of reverb, cold and fragile, instrumental", 60, "A minor"),
]
# --layers: the asking names three layers, one for each part Demucs splits out (bass, the rest, drums), in the theme's own mood,
# so every part a player collects carries something they can hear (Russell, 25 Dec 2026: some stems were nearly empty).
LAYERS = [
    "three clear layers: a deep cello and double bass line, a lead melody on glass harmonica and strings, and slow soft frame-drum and brushed cymbal",
    "three clear layers: a driving bass guitar and low brass line, a lead melody on trumpets and strings, and marching snare, timpani and cymbals",
    "three clear layers: a warm upright bass line, a lead melody on flute and acoustic guitar, and light hand percussion, shaker and brushed drums",
    "three clear layers: a pulsing synth bass line, a lead melody on a cold synth lead, and ticking electronic drums and hi-hats",
    "three clear layers: a low sub bass drone and bass line, a lead melody on music box and choir, and sparse soft ticking percussion and rimshots",
]
PARTS = ["low", "middle", "high"]
LEAST_SHARE = 0.15  # the pass mark: every part carries at least this share of its theme's energy, in every theme


def make(folder: Path, seconds: float, seed: int, layers: bool = False) -> list:
    """The five themes, made one at a time on ACE-Step: [seconds each]."""
    comfy = Path((ROOT / "tools" / "comfyui_path.txt").read_text(encoding="utf-8").strip())
    started = jt.start("ComfyUI", jt.COMFY + "/system_stats", [str(comfy / "python_embeded" / "python.exe"), "-s", "ComfyUI/main.py",
                       "--windows-standalone-build", "--disable-auto-launch"] + jt.COMFY_SWITCHES, comfy, folder / "comfyui.log")
    times = []
    try:
        for n, (about, tags, bpm, key) in enumerate(THEMES):
            words = tags + ", " + LAYERS[n] if layers else tags
            secs = jt.theme(folder / ("theme_%d.flac" % n), seed + n, words, bpm, key, seconds)
            times.append(round(secs, 1))
            print("theme %d (%s): %.1f s" % (n, about, secs), flush=True)
    finally:
        if started:
            started.kill()  # ACE-Step off the card before Demucs
    return times


def load(path: Path) -> np.ndarray:
    """A sound as stereo at RATE: [2, samples]."""
    data, rate = sf.read(str(path), always_2d=True)
    data = data.T.astype(np.float32)
    if data.shape[0] == 1:
        data = np.repeat(data, 2, axis=0)
    if rate != RATE:
        g = np.gcd(RATE, rate)
        data = signal.resample_poly(data, RATE // g, rate // g, axis=1).astype(np.float32)
    return data


def by_filters(wav: np.ndarray) -> dict:
    low = signal.butter(6, 200, "lowpass", fs=RATE, output="sos")
    mid = signal.butter(6, [200, 2000], "bandpass", fs=RATE, output="sos")
    high = signal.butter(6, 2000, "highpass", fs=RATE, output="sos")
    return {"low": signal.sosfiltfilt(low, wav), "middle": signal.sosfiltfilt(mid, wav), "high": signal.sosfiltfilt(high, wav)}


def by_stems(wavs: list) -> list:
    """Demucs's htdemucs on the card: each theme's {low: bass, middle: other + vocals, high: drums}."""
    import torch
    from demucs.apply import apply_model
    from demucs.pretrained import get_model
    model = get_model("htdemucs")
    model.eval()
    device = "cuda" if torch.cuda.is_available() else "cpu"
    out = []
    for wav in wavs:
        t0 = time.time()
        with torch.no_grad():
            stems = apply_model(model, torch.from_numpy(wav)[None], device=device, progress=False)[0].numpy()
        named = dict(zip(model.sources, stems))
        out.append({"low": named["bass"], "middle": named["other"] + named["vocals"], "high": named["drums"], "_s": time.time() - t0})
    del model
    if device == "cuda":
        torch.cuda.empty_cache()
    return out


# What's heard, as numbers: a spectrogram, and from it loudness in bands, harmony (the 12 notes) and rhythm (onsets).

def spectrum(wav: np.ndarray) -> tuple:
    mono = wav.mean(axis=0)
    freqs, _, z = signal.stft(mono, fs=RATE, nperseg=4096, noverlap=3072)
    return freqs, np.abs(z)


def bands(freqs: np.ndarray, mag: np.ndarray) -> np.ndarray:
    edges = np.geomspace(30, 16000, 25)
    rows = [mag[(freqs >= lo) & (freqs < hi)].sum(axis=0) for lo, hi in zip(edges[:-1], edges[1:])]
    return np.log1p(np.array(rows))


def chroma(freqs: np.ndarray, mag: np.ndarray) -> np.ndarray:
    """The 12 notes' strength at each moment, from 55 Hz to 5 kHz: [12, frames]."""
    keep = (freqs >= 55) & (freqs <= 5000)
    note = np.round(12 * np.log2(freqs[keep] / 440.0)).astype(int) % 12
    out = np.zeros((12, mag.shape[1]))
    np.add.at(out, note, mag[keep] ** 2)
    return out


def onsets(mag: np.ndarray) -> np.ndarray:
    flux = np.maximum(np.diff(np.log1p(mag), axis=1), 0).sum(axis=0)
    return np.concatenate([[0.0], flux])


def fingerprint(wav: np.ndarray) -> np.ndarray:
    freqs, mag = spectrum(wav)
    b = bands(freqs, mag)
    c = chroma(freqs, mag).sum(axis=1)
    c = c / (c.sum() + 1e-9)
    return np.concatenate([b.mean(axis=1) / (b.mean() + 1e-9), b.std(axis=1) / (b.mean() + 1e-9), c * 12])


def distance(a: np.ndarray, b: np.ndarray) -> float:
    return float(1 - np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b) + 1e-9))


def harmony_match(a: np.ndarray, b: np.ndarray) -> float:
    """How alike two chroma runs are, moment by moment (cosine, averaged over the moments where both sound)."""
    n = min(a.shape[1], b.shape[1])
    a, b = a[:, :n], b[:, :n]
    na, nb = np.linalg.norm(a, axis=0), np.linalg.norm(b, axis=0)
    live = (na > na.max() * 0.01) & (nb > nb.max() * 0.01)
    if not live.any():
        return 0.0
    return float(np.mean((a[:, live] * b[:, live]).sum(axis=0) / (na[live] * nb[live])))


def rhythm_match(a: np.ndarray, b: np.ndarray) -> float:
    n = min(len(a), len(b))
    if n < 3 or a[:n].std() == 0 or b[:n].std() == 0:
        return 0.0
    return float(np.corrcoef(a[:n], b[:n])[0, 1])


def measure(wavs: list, splits: dict) -> dict:
    report = {"apart": {}, "parts": {}}
    prints = [fingerprint(w) for w in wavs]
    halves = [distance(fingerprint(w[:, :w.shape[1] // 2]), fingerprint(w[:, w.shape[1] // 2:])) for w in wavs]
    pairs = {"%d-%d" % (i, j): round(distance(prints[i], prints[j]), 4) for i in range(len(wavs)) for j in range(i + 1, len(wavs))}
    report["apart"] = {"pairs": pairs, "own_halves": [round(h, 4) for h in halves],
                       "closest_pair": min(pairs.values()), "furthest_halves": round(max(halves), 4)}
    whole = []
    for w in wavs:
        freqs, mag = spectrum(w)
        whole.append((chroma(freqs, mag), onsets(mag), float((w ** 2).sum())))
    for method, per_theme in splits.items():
        rows = []
        for i, parts in enumerate(per_theme):
            for part in PARTS:
                freqs, mag = spectrum(parts[part])
                c, o = chroma(freqs, mag), onsets(mag)
                harm = [harmony_match(c, whole[j][0]) for j in range(len(wavs))]
                rhy = [rhythm_match(o, whole[j][1]) for j in range(len(wavs))]
                own = 0.5 * harm[i] + 0.5 * rhy[i]
                best_other = max(0.5 * harm[j] + 0.5 * rhy[j] for j in range(len(wavs)) if j != i)
                rows.append({"theme": i, "part": part, "energy_share": round(float((parts[part] ** 2).sum()) / (whole[i][2] + 1e-9), 3),
                             "harmony": round(harm[i], 3), "rhythm": round(rhy[i], 3), "margin_over_other_themes": round(own - best_other, 3)})
        report["parts"][method] = rows
    return report


def summary(report: dict, times: list, stem_s: list, seconds: float) -> str:
    a = report["apart"]
    told = a["closest_pair"] > a["furthest_halves"]
    lines = ["# Themes: told apart, and a part coming back", "",
             "Five themes of %.0f s on ACE-Step 1.5 turbo%s, each split by filters and by Demucs stems%s." % (
                 seconds, (" (%s s each to make)" % ", ".join(str(t) for t in times)) if times else "",
                 (" (%s s each to split)" % ", ".join("%.1f" % s for s in stem_s)) if stem_s else ""), "",
             "## Told apart?", "",
             "Fingerprint distance (0 the same, 1 nothing alike): the closest two themes %.3f; the most a theme differs from itself, half against half, %.3f. **%s**" % (
                 a["closest_pair"], a["furthest_halves"],
                 "Every pair is further apart than any theme from itself: told apart by the numbers." if told else "Some pair is no further apart than a theme from itself: not told apart by the numbers."),
             "", "| Pair | Distance |", "|---|---|"] + ["| %s | %.3f |" % (k, v) for k, v in a["pairs"].items()] + [
             "", "## What each part carries", "",
             "Energy: the part's share of the theme's. Harmony: its notes against the whole theme's, moment by moment (1 the same). "
             "Rhythm: its hits against the whole's (1 the same). Margin: how much better it matches its own theme than the best of the other four "
             "(above 0: it picks out its own theme).", ""]
    for method, rows in report["parts"].items():
        lines += ["### %s" % method.capitalize(), "", "| Part | Energy | Harmony | Rhythm | Margin | Picks its own theme |", "|---|---|---|---|---|---|"]
        for part in PARTS:
            mine = [r for r in rows if r["part"] == part]
            mean = {k: float(np.mean([r[k] for r in mine])) for k in ("energy_share", "harmony", "rhythm", "margin_over_other_themes")}
            lines.append("| %s | %.2f | %.2f | %.2f | %.2f | %d of %d |" % (part, mean["energy_share"], mean["harmony"], mean["rhythm"],
                                                                         mean["margin_over_other_themes"], sum(r["margin_over_other_themes"] > 0 for r in mine), len(mine)))
        lines.append("")
    lines += ["## Every part heard? (the quietest part of each theme)", "",
              "A collected part must make a difference you can hear, so what counts is each theme's quietest part, not the average. "
              "Passes if every part carries at least %d%% of its theme's energy, in every theme." % round(LEAST_SHARE * 100), "",
              "| Split | %s | Passes |" % " | ".join("theme %d" % n for n in range(len(THEMES))), "|---|%s---|" % ("---|" * len(THEMES))]
    for method, rows in report["parts"].items():
        least = [min((r["energy_share"], r["part"]) for r in rows if r["theme"] == n) for n in range(len(THEMES))]
        report.setdefault("quietest", {})[method] = [{"share": sh, "part": pt} for sh, pt in least]
        lines.append("| %s | %s | %s |" % (method, " | ".join("%.1f%% (%s)" % (sh * 100, pt) for sh, pt in least),
                                          "yes" if all(sh >= LEAST_SHARE for sh, _ in least) else "no"))
    lines.append("")
    lines += ["## For Russell's ears", "",
              "The numbers can't say whether a part *sounds* like its theme coming back. To hear it: play `theme_<n>.flac`, then `parts/<method>_<part>_<n>.wav` "
              "(filters or stems; low, middle, high), and ask: would I know this part was that theme? And are the five themes different enough to choose "
              "a wormhole by ear?", ""] + ["- theme %d: %s" % (n, t[0]) for n, t in enumerate(THEMES)]
    return "\n".join(lines) + "\n"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--label", default=time.strftime("%Y%m%d-%H%M"))
    ap.add_argument("--seconds", type=float, default=45.0)
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--skip-make", action="store_true", help="measure the themes already in the folder")
    ap.add_argument("--layers", action="store_true", help="the asking names three layers in every theme (bass, lead, percussion)")
    a = ap.parse_args()
    folder = OUT / a.label
    (folder / "parts").mkdir(parents=True, exist_ok=True)
    times = [] if a.skip_make else make(folder, a.seconds, a.seed, a.layers)
    wavs = [load(folder / ("theme_%d.flac" % n)) for n in range(len(THEMES))]
    filtered = [by_filters(w) for w in wavs]
    stems = by_stems(wavs)
    stem_s = [s.pop("_s") for s in stems]
    for method, per_theme in (("filters", filtered), ("stems", stems)):
        for n, parts in enumerate(per_theme):
            for part in PARTS:
                sf.write(str(folder / "parts" / ("%s_%s_%d.wav" % (method, part, n))), parts[part].T, RATE)
    report = measure(wavs, {"filters": filtered, "stems": stems})
    report.update({"make_s": times, "split_s": [round(s, 1) for s in stem_s], "themes": [t[0] for t in THEMES], "layers": a.layers,
                   "seed": a.seed})
    text = summary(report, times, stem_s, a.seconds)
    (folder / "report.json").write_text(json.dumps(report, indent=1), encoding="utf-8")
    (folder / "report.md").write_text(text, encoding="utf-8")
    print(text)


if __name__ == "__main__":
    main()
