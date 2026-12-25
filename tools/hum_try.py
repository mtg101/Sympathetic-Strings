#!/usr/bin/env python3
"""A try-out: can the music model make a ship's hum from the captain's own Hum words? (Russell, 25 Dec 2026: a hum
steered by word lists couldn't say what he wrote; llm-tuning.md.) Not part of the game.

Starts the game's own music server (tools/made/music_server.py) on its own port with no window, asks it for short
one-part "themes" worded as an engine hum, several seeds a phrase as the yard's pictures are, and writes the sounds
and a report to reports/hum_try/<label>/ (git-ignored): each one's time, and numbers a hum can be judged by without
ears (how even its loudness is, how much of it is low, how many sudden starts a second). The listening is Russell's.

Run in ACE-Step's own Python, the card free:

    <ACE-Step>/.venv/Scripts/python tools/hum_try.py --label try-1
"""
import argparse
import json
import subprocess
import sys
import time
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
PORT = 8197  # (not the game's 8198)
FRAME = "Spaceship engine hum, one continuous steady drone, ambient sound design, sound effect, no melody, no drums, no beat, no song. The hum: %s"
PHRASES = [
    ("bubble", "A low bubble-popping pop-pop sound", 5),
    ("groan", "Low, with a groan in it", 2),
    ("glass", "A pure high note, like a finger round a wet glass", 2),
    ("choir", "A choir of machines holding one chord", 2),
]


def post(path: str, body: dict, wait: float = 600.0) -> dict:
    req = urllib.request.Request("http://127.0.0.1:%d%s" % (PORT, path), data=json.dumps(body).encode("utf-8"), headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=wait) as r:
        return json.loads(r.read())


def measure(file: Path, looped: bool) -> dict:
    """Numbers for one sound: from its middle (the faded ends left out), or all of a looped one."""
    import numpy as np
    import soundfile as sf
    wav, rate = sf.read(str(file), always_2d=True)
    whole = wav.mean(axis=1)
    mono = whole if looped else whole[int(1.0 * rate):-int(2.5 * rate)]
    # the join: the loudness of the 50 ms either side of where the end meets the start, against the whole's
    edge = rate // 20
    join = float(np.sqrt((np.concatenate([whole[-edge:], whole[:edge]]) ** 2).mean()) / max(float(np.sqrt((whole ** 2).mean())), 1e-9))
    step = float(abs(whole[0] - whole[-1]) / max(float(np.abs(np.diff(whole)).max()), 1e-9))
    hop = rate // 20  # (50 ms)
    env = np.array([np.sqrt((mono[i:i + hop] ** 2).mean()) for i in range(0, len(mono) - hop, hop)])
    rise = np.diff(env) / max(float(env.mean()), 1e-9)
    spec = np.abs(np.fft.rfft(mono * np.hanning(len(mono)))) ** 2
    freqs = np.fft.rfftfreq(len(mono), 1.0 / rate)
    return {"uneven": round(float(env.std() / max(env.mean(), 1e-9)), 2),  # 0 dead steady; over about 0.5 comes and goes
            "low_share": round(float(spec[freqs < 250].sum() / max(spec.sum(), 1e-12)), 2),
            "middle_hz": round(float((spec * freqs).sum() / max(spec.sum(), 1e-12))),
            "starts_a_s": round(float((rise > 0.5).sum() / (len(mono) / rate)), 1),
            "length_s": round(len(whole) / rate, 2), "join_level": round(join, 2), "join_step": round(step, 2)}


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--label", default="try-1")
    ap.add_argument("--seconds", type=float, default=12.0)
    ap.add_argument("--steps", type=int, default=32)
    ap.add_argument("--loop", type=float, default=0.0, help="seconds of its end blended into its start, as the game asks (0: faded ends)")
    ap.add_argument("--few", action="store_true", help="two seeds of the first phrase and one of the second only")
    a = ap.parse_args()
    ace = (HERE / "acestep_path.txt").read_text(encoding="utf-8").strip()
    out = HERE.parent / "reports" / "hum_try" / a.label
    out.mkdir(parents=True, exist_ok=True)
    flags = subprocess.CREATE_NO_WINDOW if sys.platform == "win32" else 0
    server = subprocess.Popen([sys.executable, str(HERE / "made" / "music_server.py"), "--ace", ace, "--port", str(PORT), "--offload"],
                              creationflags=flags, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    lines = ["# The music model making a ship's hum: %s\n" % a.label,
             "ACE-Step 1.5 base, %d steps, %.0f s a hum, one part from words alone. The asking: \"%s\"\n" % (a.steps, a.seconds, FRAME % "<the captain's Hum words>"),
             "| Hum words | Seed | File | Made in | Uneven (0 steady) | Share below 250 Hz | Middle of its sound | Sudden starts a second |", "|---|---|---|---|---|---|---|---|"]
    try:
        for _ in range(60):
            try:
                urllib.request.urlopen("http://127.0.0.1:%d/ready" % PORT, timeout=2)
                break
            except OSError:
                time.sleep(1)
        for key, words, seeds in ([(PHRASES[0][0], PHRASES[0][1], 2), (PHRASES[1][0], PHRASES[1][1], 1)] if a.few else PHRASES):
            for seed in range(1, seeds + 1):
                name = "%s_%d" % (key, seed)
                t0 = time.time()
                made = post("/theme", {"out": str(out), "name": name, "seconds": a.seconds, "bpm": 60, "key": "C minor", "seed": seed, "steps": a.steps, "loop_s": a.loop,
                                       "parts": [{"part": "hum", "track": "synth", "words": FRAME % words}]})
                took = time.time() - t0
                if not made.get("ok"):
                    lines.append("| %s | %d | failed: %s | %.1f s | | | | |" % (words, seed, made.get("error"), took))
                    continue
                m = measure(Path(made["files"]["hum"]), a.loop > 0)
                if a.loop > 0:
                    print("%s: %.2f s long; at the join, loudness %.2f of the whole's, step %.2f of its biggest" % (name, m["length_s"], m["join_level"], m["join_step"]), flush=True)
                lines.append("| %s | %d | `%s_hum.ogg` | %.1f s%s | %.2f | %.2f | %d Hz | %.1f |" % (
                    words, seed, name, took, " (%.0f s of it loading)" % made["load_s"] if made["load_s"] else "", m["uneven"], m["low_share"], m["middle_hz"], m["starts_a_s"]))
                print(lines[-1], flush=True)
    finally:
        try:
            post("/rest", {}, 30)
        except OSError:
            pass
        server.terminate()
    (out / "report.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("report: %s" % (out / "report.md"))


if __name__ == "__main__":
    main()
