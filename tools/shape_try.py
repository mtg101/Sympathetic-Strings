#!/usr/bin/env python3
"""Odd shapes on the real models (plan.md's yard step, "Odd shapes on the real models"): can a ship made from
the player's words alone come out as the shape they wrote? Five ships no block kit could make, each as a player
might describe it; the 9B writes the painter's prompt from the words (as the yard will), Klein paints two
pictures, TripoSR makes a rough shape of each and TRELLIS.2 makes the first one whole. Then
tools/shape_sheet.py draws each from four sides, for the eye: 4 of the 5 must read as their shape.

    python tools/shape_try.py [--label NAME] [--only cube] [--skip whole] [--frame code]

--frame code paints as the yard does (scripts/ship/picture_prompt.gd): the player's words exactly as written in
code's frame, the 9B only picking the background colour from code's list; the default (--frame 9b) has the 9B
write the whole prompt, as the first run did.
        -> reports/shape_try/<label>/: <name>_<seed>.png, _rough.glb, <name>_1_whole.glb, record.json

Reuses tools/jump_try.py's helpers (Ollama, ComfyUI with Klein and TRELLIS.2, WAISAD's shape server): starts
what isn't running with no window, and stops what it started.
"""
import argparse
import json
import shutil
import time
from pathlib import Path

import jump_try as jt

OUT = jt.ROOT / "reports" / "shape_try"
SEEDS = (1, 2)
# The yard's own (scripts/ship/picture_prompt.gd): keep the two in step.
BACKGROUNDS = ["bright green", "bright blue", "magenta", "bright yellow", "orange", "cyan"]
BACKGROUND_ASK = ("A player has described their spaceship. It will be painted on a flat background of one bright colour, which is then cut away, "
                  "so the background must be a colour that's nowhere on the ship, not even in its lights or glow. Pick that colour from the list: %s.\n"
                  "The player's own words: %s")
CODE_FRAME = ("A spaceship hovering in mid-air, the whole of it on its own with nothing cut off, seen from its front three-quarters at eye level, in soft even light, "
              "on a flat %s background: no shadow, no text, no stars. %s")
SHIPS = [
    ("cube", "The Hive: a vast black cube, every face covered in pipes, grilles and machinery, glowing green from deep inside."),
    ("sphere", "Pearl: a perfect silver sphere with a ring of small round windows round its middle and no engines you can see."),
    ("needle", "The Long Quiet: a thin white needle of a ship, ten times longer than it is wide, with one blue engine at the back."),
    ("ring", "Halo Wanderer: a great ring like a wheel, four spokes meeting at a hub in the middle where the engines sit."),
    ("whale", "Old Mother: a ship grown in the shape of a whale, grey-blue and barnacled, with fins and a long glowing mouth."),
]


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--label", default=time.strftime("%Y%m%d-%H%M"))
    ap.add_argument("--only", default="")
    ap.add_argument("--skip", default="", help="whole: leave TRELLIS.2 out")
    ap.add_argument("--frame", default="9b", choices=["9b", "code"])
    a = ap.parse_args()
    ships = [s for s in SHIPS if not a.only or s[0] == a.only]
    folder = OUT / a.label
    folder.mkdir(parents=True, exist_ok=True)
    record = {"label": a.label, "model": jt.MODEL, "frame": a.frame, "ships": []}

    def save() -> None:
        (folder / "record.json").write_text(json.dumps(record, indent=1), encoding="utf-8")

    started = []
    try:
        for name, words in ships:
            if a.frame == "code":
                answer, secs, _, _ = jt.ask(BACKGROUND_ASK % (", ".join(BACKGROUNDS), words), {"background": "string"}, 1)
                background = answer.get("background", "") if answer.get("background", "") in BACKGROUNDS else BACKGROUNDS[0]
                prompt = CODE_FRAME % (background, words)
            else:
                answer, secs, _, _ = jt.ask(jt.PICTURE_ASK % ("player's spaceship", words, jt.SHIP_FRAME), {"prompt": "string"}, 1)
                background, prompt = "", answer.get("prompt", "")
            record["ships"].append({"name": name, "words": words, "background": background, "prompt": prompt, "prompt_s": round(secs, 1)})
            print("prompt  %-7s %5.1f s  %s  %s" % (name, secs, background, prompt[:100]), flush=True)
            save()
        jt.unload_ollama()
        comfy = Path((jt.ROOT / "tools" / "comfyui_path.txt").read_text(encoding="utf-8").strip())
        started.append(jt.start("ComfyUI", jt.COMFY + "/system_stats", [str(comfy / "python_embeded" / "python.exe"), "-s", "ComfyUI/main.py",
                                "--windows-standalone-build", "--disable-auto-launch"] + jt.COMFY_SWITCHES, comfy, folder / "comfyui.log"))
        for ship in record["ships"]:
            for seed in SEEDS:
                secs = jt.paint(ship["prompt"], seed, folder / ("%s_%d.png" % (ship["name"], seed)))
                ship["paint_s_%d" % seed] = round(secs, 1)
                print("paint   %-7s seed %d %5.1f s" % (ship["name"], seed, secs), flush=True)
            save()
        started.append(jt.start("shape server", jt.SHAPES + "/ready", [str(jt.WAISAD / ".venv-3d" / "Scripts" / "python.exe"),
                                str(jt.WAISAD / "tools" / "made" / "shape_server.py"), "--card", "--half"], jt.WAISAD, folder / "shapes.log"))
        for ship in record["ships"]:
            for seed in SEEDS:
                picture = folder / ("%s_%d.png" % (ship["name"], seed))
                t0 = time.time()
                reply = jt.post(jt.SHAPES + "/shape", {"picture": str(picture), "out": str(folder / ("%s_%d_rough.glb" % (ship["name"], seed)))})
                ship["rough_s_%d" % seed] = round(time.time() - t0, 1)
                print("rough   %-7s seed %d %5.1f s ok=%s cut=%s" % (ship["name"], seed, time.time() - t0, reply.get("ok"), reply.get("cut")), flush=True)
            save()
        jt.post(jt.SHAPES + "/rest", {})
        if "whole" not in a.skip:
            made = comfy / "ComfyUI" / "output" / "strings_whole"
            for ship in record["ships"]:
                stem = "%s_1_whole" % ship["name"]
                before = set(made.glob(stem + "*.glb")) if made.exists() else set()
                secs = jt.whole(folder / ("%s_1.png" % ship["name"]), folder / (stem + ".glb"))
                new = sorted(set(made.glob(stem + "*.glb")) - before, key=lambda p: p.stat().st_mtime)
                if new:
                    shutil.copyfile(new[-1], folder / (stem + ".glb"))
                ship["whole_s"] = round(secs, 1)
                ship["whole_kept"] = bool(new)  # (no file: TRELLIS.2 failed; its log is ComfyUI's)
                print("whole   %-7s %5.1f s %s" % (ship["name"], secs, "kept" if new else "NOT FOUND"), flush=True)
                save()
    finally:
        for proc in started:
            if proc:
                proc.kill()
    print(folder)


if __name__ == "__main__":
    main()
