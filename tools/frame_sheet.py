#!/usr/bin/env python3
"""A sheet of tools/frame_try.py's pictures: a row for each frame and ship, the four seeds across. Needs Pillow
(ComfyUI's own Python has it).

    <python with Pillow> tools/frame_sheet.py reports/frame_try/<label>   -> <label>/sheet.png
"""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

TILE = 192
LABEL = 150


def main() -> None:
    folder = Path(sys.argv[1])
    record = json.loads((folder / "record.json").read_text(encoding="utf-8"))
    rows = [(frame, ship) for frame in record["frames"] for ship in record["ships"]]
    seeds = record["seeds"]
    sheet = Image.new("RGB", (LABEL + TILE * len(seeds), TILE * len(rows)), "white")
    draw = ImageDraw.Draw(sheet)
    for r, (frame, ship) in enumerate(rows):
        draw.text((8, r * TILE + TILE // 2 - 10), "%s\n%s" % (frame, ship), fill="black")
        for c, seed in enumerate(seeds):
            path = folder / ("%s_%s_%d.png" % (frame, ship, seed))
            if path.exists():
                sheet.paste(Image.open(path).convert("RGB").resize((TILE, TILE)), (LABEL + c * TILE, r * TILE))
    sheet.save(folder / "sheet.png")
    print(folder / "sheet.png")


if __name__ == "__main__":
    main()
