#!/usr/bin/env python3
"""The yard's picture frame tried (scripts/ship/picture_prompt.gd): does the frame make Klein paint a ship for
space, even when the player's words sound like a boat? Russell's whaler came out a sea-going trawler (24 Dec).
Each frame paints the same ships on the yard's own seeds (1 to 4), the player's words as written, each ship's
background fixed (the 9B's pick isn't what's being tried). Klein only: ComfyUI started with no window if it
isn't up, and stopped after if this started it.

    python tools/frame_try.py [--label NAME] [--frames now,space,scifi]
        -> reports/frame_try/<label>/<frame>_<ship>_<seed>.png, record.json
    then a sheet: tools/frame_sheet.py reports/frame_try/<label> (with a Python that has Pillow)
"""
import argparse
import json
import time
from pathlib import Path

import jump_try as jt

OUT = jt.ROOT / "reports" / "frame_try"
SEEDS = (1, 2, 3, 4)
TAIL = ("the whole of it on its own with nothing cut off, seen from its front three-quarters at eye level, in soft even light, "
        "on a flat %s background: no shadow, no text, no stars. %s")
FRAMES = {
    "now": "A spaceship, " + TAIL,  # (the frame before these rounds; "hover" is the yard's since)
    "space": "A spaceship that flies in outer space, hovering in mid-air, " + TAIL,
    "scifi": "A science-fiction spacecraft, built to fly between the stars and hovering in mid-air, " + TAIL,
    # Round 2 (space and scifi stuck a stray starship on the cube):
    "hover": "A spaceship hovering in mid-air, " + TAIL,
    "starship": "A starship of the far future hovering in mid-air, " + TAIL,
    "future": "A spaceship, hovering in mid-air: one ship alone, whatever it looks like made for flying through space in the far future, " + TAIL,
}
SHIPS = [
    ("whaler", "orange", "An old whaling ship, refitted for the stars: patched copper and green glass. It grumbles about everything, "
     "but it would never leave you behind."),
    ("galleon", "cyan", "The Brine Queen: an old wooden sailing galleon, masts and rigging and a carved figurehead, refitted to sail the void."),
    ("submarine", "magenta", "Deep Patience: a rusty submarine of riveted plates with a periscope, refitted to dive between the stars."),
    ("cube", "bright blue", "The Hive: a vast black cube, every face covered in pipes, grilles and machinery, glowing green from deep inside."),
    ("sphere", "bright green", "Pearl: a perfect silver sphere with a ring of small round windows round its middle and no engines you can see."),
]


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--label", default=time.strftime("%Y%m%d-%H%M"))
    ap.add_argument("--frames", default=",".join(FRAMES))
    a = ap.parse_args()
    folder = OUT / a.label
    folder.mkdir(parents=True, exist_ok=True)
    record = {"label": a.label, "frames": {}, "ships": [s[0] for s in SHIPS], "seeds": list(SEEDS), "seconds": {}}
    comfy = Path((jt.ROOT / "tools" / "comfyui_path.txt").read_text(encoding="utf-8").strip())
    started = jt.start("ComfyUI", jt.COMFY + "/system_stats", [str(comfy / "python_embeded" / "python.exe"), "-s", "ComfyUI/main.py",
                       "--windows-standalone-build", "--disable-auto-launch"] + jt.COMFY_SWITCHES, comfy, folder / "comfyui.log")
    try:
        for frame in a.frames.split(","):
            record["frames"][frame] = FRAMES[frame]
            for name, background, words in SHIPS:
                for seed in SEEDS:
                    stem = "%s_%s_%d" % (frame, name, seed)
                    secs = jt.paint(FRAMES[frame] % (background, words), seed, folder / (stem + ".png"))
                    record["seconds"][stem] = round(secs, 1)
                    print("%-6s %-9s seed %d %5.1f s" % (frame, name, seed, secs), flush=True)
                (folder / "record.json").write_text(json.dumps(record, indent=1), encoding="utf-8")
    finally:
        if started:
            started.kill()
    print(folder)


if __name__ == "__main__":
    main()
