#!/usr/bin/env python3
"""The music server: a system's theme made a part at a time (concept: "Themes"), for the game's composer
(scripts/ai/ace_composer.gd).

ACE-Step 1.5's own code and base model (lego makes each part its own track; not in ComfyUI). The first part is made
from words alone, each later one by lego onto what's there so far, as tools/layer_try.py tried it (llm-tuning.md,
25 Dec 2026). Code, not the model, sets each part's level: every part is brought to the same loudness, so one that's
back is always heard. Each part's ends are faded, so the loop turns over without a click.

Started by the game with no window, in ACE-Step's own Python (<ACE-Step>/.venv), its folder from tools/acestep_path.txt:

    <ACE-Step>/.venv/Scripts/python tools/made/music_server.py --ace <ACE-Step> [--port 8198]

It answers at once; the model loads at the first theme (about 5 s once the disk has it) and leaves the card at
/rest, to load again at the next theme (the concept: the card does one heavy job at a time).

    GET  /ready  -> {"ok": true, "loaded": false}
    POST /theme  {"out": folder, "name": "s3", "seconds": 45, "bpm": 95, "key": "G major", "seed": 7, "steps": 32,
                  "parts": [{"part": "low", "track": "bass", "words": "..."}, ...]}
                 -> {"ok": true, "files": {"low": path, ...}, "seconds": {"low": 5.5, ...}, "load_s": 6.6,
                     "quiet": ["high"]}   (quiet: parts that came out all but empty; no level rescues those)
                 With "loop_s": 1.5 (a ship's hum: scripts/ship/hum_maker.gd) each part is made seamless instead of
                 faded: the model's own soft start and dying end are cut off (LOOP_SKIP), then its last 1.5 seconds
                 are blended into its first 1.5 and cut off, so its end runs straight on into its start
                 ("seconds" less 3 long).
    POST /rest   -> {"ok": true}   (the model off the card)
    POST /stop   -> {"ok": true}   (the theme being made stops after the part it's on)
"""
import argparse
import gc
import json
import re
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

MAKER = {}  # "ace": ACE-Step's folder; "dit": its handler once loaded
LOCK = threading.Lock()  # one theme at a time
STOP = threading.Event()
# Each part's loudness as the game plays it (root mean square), and the most its peaks may reach.
LEVEL = 0.1
PEAK = 0.9
# A part quieter than this as it came (root mean square) is all but empty.
EMPTY = 0.003
FADE_IN, FADE_OUT = 0.3, 2.0  # seconds, at each part's ends, so the loop turns over
LOOP_SKIP = (0.5, 1.0)  # seconds cut from a looped part's start and end first: the model fades in and dies away there


def load() -> float:
    """ACE-Step's base model onto the card, if it isn't there: the seconds it took."""
    if "dit" in MAKER:
        return 0.0
    t0 = time.time()
    if str(MAKER["ace"]) not in sys.path:
        sys.path.insert(0, str(MAKER["ace"]))
    from acestep.handler import AceStepHandler
    dit = AceStepHandler()
    status, ok = dit.initialize_service(project_root=str(MAKER["ace"]), config_path="acestep-v15-base", device="cuda", offload_to_cpu=bool(MAKER.get("offload")))
    if not ok:
        raise RuntimeError("ACE-Step's base model didn't load: %s" % status)
    MAKER["dit"] = dit
    return time.time() - t0


def rest() -> dict:
    """The model off the card (dropped: it loads again from the disk's cache at the next theme)."""
    with LOCK:
        if "dit" in MAKER:
            del MAKER["dit"]
            gc.collect()
            import torch
            torch.cuda.empty_cache()
            return {"ok": True, "card_mb": round(torch.cuda.memory_allocated() / 1e6)}
    return {"ok": True, "card_mb": 0}


def _one(dit, task: str, track: str, words: str, src, asked: dict, seed: int, raw: Path):
    """One part made: (its sound as ACE-Step saved it, the seconds it took)."""
    from acestep.inference import GenerationConfig, GenerationParams, generate_music
    params = GenerationParams(task_type=task, caption=words, lyrics="[Instrumental]", instrumental=True, bpm=int(asked["bpm"]),
                              keyscale=str(asked["key"]), timesignature="4", duration=float(asked["seconds"]),
                              inference_steps=int(asked.get("steps", 32)), guidance_scale=7.0, seed=seed, thinking=False,
                              use_cot_metas=False, use_cot_caption=False, use_cot_language=False)
    if task == "lego":
        params.src_audio = str(src)
        params.instruction = "Generate the %s track based on the audio context:" % track
        params.repainting_start, params.repainting_end = 0.0, -1
    config = GenerationConfig(batch_size=1, use_random_seed=False, seeds=[seed], audio_format="flac")
    t0 = time.time()
    result = generate_music(dit, None, params, config, save_dir=str(raw))
    if not result.success:
        raise RuntimeError("%s: %s" % (track, result.error))
    return Path(result.audios[0]["path"]), time.time() - t0


def looped(wav, n: int):
    """A sound made to run on into itself: its last n samples blended into its first n (at even loudness), then cut off."""
    import numpy as np
    t = np.linspace(0.0, np.pi / 2, n, dtype=np.float32)[:, None]
    out = wav[:-n].copy()
    out[:n] = wav[:n] * np.sin(t) + wav[-n:] * np.cos(t)
    return out


def theme(asked: dict) -> dict:
    """A theme's parts, in the order asked: the first from words alone, each other added onto those before."""
    import numpy as np
    import soundfile as sf
    if not re.fullmatch(r"[A-Za-z0-9_]+", str(asked["name"])):  # (a file's name, never a path)
        raise ValueError("a theme's name is letters, digits and _ only")
    with LOCK:
        STOP.clear()
        load_s = load()
        out = Path(asked["out"])
        raw = out / ("%s_raw" % asked["name"])
        raw.mkdir(parents=True, exist_ok=True)
        made, files, seconds, quiet, mix_path, rate = {}, {}, {}, [], None, 0
        try:
            for k, part in enumerate(asked["parts"]):
                if STOP.is_set():
                    return {"ok": False, "error": "stopped"}
                task = "text2music" if k == 0 else "lego"
                path, secs = _one(MAKER["dit"], task, str(part["track"]), str(part["words"]), mix_path, asked, int(asked["seed"]) + k, raw)
                wav, rate = sf.read(str(path), always_2d=True)
                length = int(float(asked["seconds"]) * rate)
                wav = wav[:length] if len(wav) >= length else np.pad(wav, ((0, length - len(wav)), (0, 0)))
                made[part["part"]] = wav.astype(np.float32)
                seconds[part["part"]] = round(secs, 1)
                # the next part is added onto everything so far, mixed by code (so each stays its own track)
                mix = sum(made.values())
                mix_path = raw / ("so_far_%d.wav" % k)
                sf.write(str(mix_path), mix / max(1.0, float(np.abs(mix).max())), rate)
            for name, wav in made.items():
                rms = float(np.sqrt((wav ** 2).mean()))
                if rms < EMPTY:
                    quiet.append(name)
                gain = min(LEVEL / max(rms, 1e-6), PEAK / max(float(np.abs(wav).max()), 1e-6))
                wav = wav * gain
                n_loop = int(float(asked.get("loop_s", 0.0)) * rate)
                if 0 < n_loop < len(wav) // 4:
                    wav = looped(wav[int(LOOP_SKIP[0] * rate):len(wav) - int(LOOP_SKIP[1] * rate)], n_loop)
                else:
                    n_in, n_out = int(FADE_IN * rate), int(FADE_OUT * rate)
                    wav[:n_in] *= np.linspace(0.0, 1.0, n_in, dtype=np.float32)[:, None]
                    wav[-n_out:] *= np.linspace(1.0, 0.0, n_out, dtype=np.float32)[:, None]
                file = out / ("%s_%s.ogg" % (asked["name"], name))
                with sf.SoundFile(str(file), "w", samplerate=rate, channels=wav.shape[1], format="OGG", subtype="VORBIS") as f:
                    for at in range(0, len(wav), rate):  # (a second at a time: libsndfile has crashed on a long Vorbis write in one go)
                        f.write(wav[at:at + rate])
                files[name] = str(file).replace("\\", "/")
        finally:
            for left in raw.glob("*"):
                left.unlink()
            raw.rmdir()
        return {"ok": True, "files": files, "seconds": seconds, "load_s": round(load_s, 1), "quiet": quiet}


class Handler(BaseHTTPRequestHandler):
    def _reply(self, body: dict) -> None:
        data = json.dumps(body).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):  # noqa: N802
        self._reply({"ok": True, "loaded": "dit" in MAKER})

    def do_POST(self):  # noqa: N802
        try:
            asked = json.loads(self.rfile.read(int(self.headers.get("Content-Length", 0))) or b"{}")
            if self.path == "/rest":
                self._reply(rest())
            elif self.path == "/stop":
                STOP.set()
                self._reply({"ok": True})
            else:
                self._reply(theme(asked))
        except Exception as e:  # anything wrong goes back as the reply, and the server carries on
            self._reply({"ok": False, "error": "%s: %s" % (type(e).__name__, e)})

    def log_message(self, *args) -> None:  # (quiet: the game's run log says what was asked)
        pass


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--ace", required=True, help="ACE-Step 1.5's folder")
    ap.add_argument("--port", type=int, default=8198)
    ap.add_argument("--offload", action="store_true", help="keep only the piece in use on the card (less of the card, a little slower)")
    a = ap.parse_args()
    MAKER["ace"] = Path(a.ace)
    MAKER["offload"] = a.offload
    print("music server on 127.0.0.1:%d" % a.port, flush=True)
    ThreadingHTTPServer(("127.0.0.1", a.port), Handler).serve_forever()


if __name__ == "__main__":
    main()
