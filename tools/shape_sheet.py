"""The odd shapes' sheet (tools/shape_try.py's): for each ship, its pictures, then its rough shapes and its whole
one seen from four sides (front, right, back, left, from a little above), drawn without a window with WAISAD's
tools/maker_sheet.py. For the eye: does each read as the shape its words said?

    <WAISAD>\\.venv-3d\\Scripts\\python tools/shape_sheet.py reports/shape_try/<label>
        -> reports/shape_try/<label>/sheet.png
"""
import json
import pathlib
import sys

from PIL import Image, ImageDraw

WAISAD = pathlib.Path("C:/Code/Claude/WAISAD")
sys.path.insert(0, str(WAISAD / "tools"))
sys.path.insert(0, str(WAISAD / "tools" / "made"))
import trimesh  # noqa: E402
from maker_sheet import CELL, SIDES, draw  # noqa: E402
from whole import corner_colours  # noqa: E402


def load(path: pathlib.Path, linear: bool):
    if not path.exists():
        return None
    mesh = trimesh.load(path, force="mesh", process=False)
    mesh.metadata["corner_colours"] = corner_colours(str(path), linear=linear)
    return mesh


def main() -> None:
    folder = pathlib.Path(sys.argv[1])
    ships = json.loads((folder / "record.json").read_text(encoding="utf-8"))["ships"]
    rows = []  # (label, picture, mesh)
    for ship in ships:
        n = ship["name"]
        rows.append(("%s seed 1, rough" % n, folder / ("%s_1.png" % n), load(folder / ("%s_1_rough.glb" % n), False)))
        rows.append(("%s seed 1, whole" % n, None, load(folder / ("%s_1_whole.glb" % n), True)))
        rows.append(("%s seed 2, rough" % n, folder / ("%s_2.png" % n), load(folder / ("%s_2_rough.glb" % n), False)))
    sheet = Image.new("RGB", (CELL * 5, CELL * len(rows) + 20), "white")
    pen = ImageDraw.Draw(sheet)
    for j, (side, _) in enumerate(SIDES):
        pen.text((CELL * (1 + j) + 5, 4), side, fill="black")
    for r, (label, picture, mesh) in enumerate(rows):
        y = 20 + r * CELL
        if picture is not None and picture.exists():
            sheet.paste(Image.open(picture).convert("RGB").resize((CELL, CELL)), (0, y))
        for j, (_, turn) in enumerate(SIDES):
            cell = Image.new("RGB", (CELL, CELL), (235, 235, 235))
            if mesh is not None:
                draw(mesh, turn, cell)
            else:
                ImageDraw.Draw(cell).text((10, CELL / 2), "not made", fill="black")
            ImageDraw.Draw(cell).text((4, 4), label, fill="black")
            sheet.paste(cell, (CELL * (1 + j), y))
    out = folder / "sheet.png"
    sheet.save(out)
    print(out)


if __name__ == "__main__":
    main()
