#!/usr/bin/env python3
"""TRELLIS.2's baked textures against its corner colours (plan-details: the yard's steps): one round.

The whole model's colours are TRELLIS.2's colour field, kept today at the 20,000 corners of its shape (PaintMesh,
WAISAD's recipe) and blended between them. Baked, the same field is written into one texture of the ship's own
(UnwrapMesh, BakeTextureFromVoxel from the dense mesh before it's cut down, ApplyTextureToMesh): finer, maybe no
brighter. Russell's whaler came out dull on its corners (24 Dec: brightness 0.23 against the picture's 0.41).

For each picture: both recipes on the same seeds, timed; each measured against the picture's own ship (the pixels
the shape server's cut keeps): brightness, saturation and the share where green's strongest, all 0-1, over points
spread evenly on the surface; and a sheet: the picture, the corners, the baked, drawn from the front three-quarters.
Passes if the baked come closer to the picture on most pictures, at no more than 10 s more; one round either way.

    <WAISAD's .venv-3d python> tools/texture_try.py [--label NAME] [--size 1024]
        -> reports/texture_try/<label>/ (record.json, sheet.png, the shapes), a summary printed

Needs ComfyUI at tools/comfyui_path.txt (this PC's own) with TRELLIS.2 (WAISAD's nodes); starts it with no window
if it isn't running, and stops what it started. The card must be free.
"""
import argparse
import colorsys
import json
import math
import shutil
import sys
import time
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "tools" / "made"))
import jump_try as jt  # noqa: E402  (ComfyUI started, asked and waited for)
import shape_server as ss  # noqa: E402  (the cut, and corner colours read from a .glb)

PICTURES = [
    ("whaler", Path.home() / "AppData/Roaming/Godot/app_userdata/Sympathetic Strings/yard/picture_4.png"),  # (the yard's, while it lasts)
    ("cube", ROOT / "reports/shape_try/odd-code-frame/cube_1.png"),
    ("needle", ROOT / "reports/shape_try/odd-code-frame/needle_1.png"),
    ("ring", ROOT / "reports/shape_try/odd-code-frame/ring_1.png"),
    ("sphere", ROOT / "reports/shape_try/odd-code-frame/sphere_1.png"),
    ("whale", ROOT / "reports/shape_try/odd-code-frame/whale_1.png"),
]
VIEW = 300


def recipe(baked: bool, size: int) -> dict:
    flow = json.loads((ROOT / "tools" / "made" / "trellis_api.json").read_text(encoding="utf-8"))
    if baked:
        del flow["paint"]
        flow["unwrap"] = {"class_type": "UnwrapMesh", "inputs": {"mesh": ["smooth", 0], "segmenter": "pec", "resolution": size, "padding": 2,
                                                                   "weld_distance": 0.0}}
        flow["bake"] = {"class_type": "BakeTextureFromVoxel", "inputs": {"mesh": ["unwrap", 0], "voxel_colors": ["colours", 0], "texture_size": size,
                                                                           "reference_mesh": ["solid", 0]}}
        flow["apply"] = {"class_type": "ApplyTextureToMesh", "inputs": {"mesh": ["unwrap", 0], "base_color": ["bake", 0], "metallic": ["bake", 1],
                                                                          "roughness": ["bake", 2]}}
        flow["save"]["inputs"]["mesh"] = ["apply", 0]
    return flow


def make(picture: Path, out: Path, baked: bool, size: int, comfy: Path) -> float:
    flow = recipe(baked, size)
    flow["img"]["inputs"]["image"] = jt.upload(picture)
    flow["save"]["inputs"]["filename_prefix"] = "strings_texture/" + out.stem
    folder = comfy / "ComfyUI" / "output" / "strings_texture"
    before = set(folder.glob(out.stem + "*.glb")) if folder.exists() else set()
    t0 = time.time()
    pid = jt.post(jt.COMFY + "/prompt", {"prompt": flow})["prompt_id"]
    while True:
        time.sleep(0.5)
        hist = json.loads(jt.get(jt.COMFY + "/history/" + pid))
        if pid in hist:
            break
        if time.time() - t0 > 900:
            raise RuntimeError("no shape in 900 s")
    secs = time.time() - t0
    status = hist[pid].get("status", {})
    new = sorted(set(folder.glob(out.stem + "*.glb")) - before, key=lambda p: p.stat().st_mtime) if folder.exists() else []
    if status.get("status_str") != "success" or not new:
        raise RuntimeError("TRELLIS.2 failed: %s" % json.dumps(status)[:600])
    shutil.move(str(new[-1]), out)
    return secs


def surface(path: Path, baked: bool):
    """The shape (trimesh) and the colour at each of 20,000 points spread evenly on it (0-1 sRGB)."""
    import trimesh
    if baked:
        mesh = trimesh.load(path, force="mesh", process=False)
        points, faces = trimesh.sample.sample_surface_even(mesh, 20000, seed=1)
        uv = barycentric_uv(mesh, points, faces)
        colours = trimesh.visual.uv_to_color(uv, mesh.visual.material.baseColorTexture)[:, :3] / 255.0
        return mesh, colours
    mesh = trimesh.load(path, force="mesh", process=False)
    own = ss.corner_colours(str(path)) / 255.0
    points, faces = trimesh.sample.sample_surface_even(mesh, 20000, seed=1)
    bary = trimesh.triangles.points_to_barycentric(mesh.triangles[faces], points)
    colours = (own[mesh.faces[faces]] * bary[:, :, None]).sum(axis=1)
    mesh.visual = trimesh.visual.ColorVisuals(mesh, vertex_colors=np.column_stack([own * 255, np.full(len(own), 255)]).astype(np.uint8))
    return mesh, colours


def barycentric_uv(mesh, points, faces):
    import trimesh
    bary = trimesh.triangles.points_to_barycentric(mesh.triangles[faces], points)
    return (mesh.visual.uv[mesh.faces[faces]] * bary[:, :, None]).sum(axis=1)


def measure(colours) -> dict:
    hsv = np.array([colorsys.rgb_to_hsv(*c) for c in colours[::5]])
    green = (colours[:, 1] > colours[:, 0]) & (colours[:, 1] > colours[:, 2])
    return {"brightness": round(float(hsv[:, 2].mean()), 3), "saturation": round(float(hsv[:, 1].mean()), 3), "green": round(float(green.mean()), 3),
            "mean_rgb": [int(v) for v in colours.mean(axis=0) * 255]}


def picture_measure(path: Path) -> dict:
    painted = Image.open(path).convert("RGB")
    cut = ss.cut_out(painted)
    keep = np.array(cut)[:, :, 3] > 200 if cut is not None else np.ones(painted.size[::-1], bool)
    return measure(np.array(painted).astype(float)[keep] / 255.0)


def draw(mesh, baked: bool, title: str) -> Image.Image:
    """The shape from its front three-quarters, a little above, lit from the viewer: each pixel its own colour."""
    v = mesh.vertices - (mesh.bounds[0] + mesh.bounds[1]) / 2
    v = v / max((mesh.bounds[1] - mesh.bounds[0]).max(), 1e-6)
    yaw, pitch = math.radians(35), math.radians(20)
    turn = np.array([[math.cos(yaw), 0, math.sin(yaw)], [0, 1, 0], [-math.sin(yaw), 0, math.cos(yaw)]])
    tip = np.array([[1, 0, 0], [0, math.cos(pitch), -math.sin(pitch)], [0, math.sin(pitch), math.cos(pitch)]])
    p = v @ turn.T @ tip.T
    sx, sy, depth = VIEW / 2 + p[:, 0] * VIEW * 0.85, VIEW / 2 - p[:, 1] * VIEW * 0.85, p[:, 2]
    image = np.full((VIEW, VIEW, 3), (30, 30, 48), float)
    zbuf = np.full((VIEW, VIEW), -1e9)
    texture = np.asarray(mesh.visual.material.baseColorTexture.convert("RGB"), float) if baked else None
    uv = mesh.visual.uv if baked else None
    vcol = np.asarray(mesh.visual.vertex_colors)[:, :3].astype(float) if not baked else None
    normals = np.cross(p[mesh.faces[:, 1]] - p[mesh.faces[:, 0]], p[mesh.faces[:, 2]] - p[mesh.faces[:, 0]])
    lit = np.abs(normals[:, 2]) / np.maximum(np.linalg.norm(normals, axis=1), 1e-9)
    for f, (a, b, c) in enumerate(mesh.faces):
        xs, ys = sx[[a, b, c]], sy[[a, b, c]]
        x0, x1 = max(int(xs.min()), 0), min(int(xs.max()) + 1, VIEW - 1)
        y0, y1 = max(int(ys.min()), 0), min(int(ys.max()) + 1, VIEW - 1)
        if x1 < x0 or y1 < y0:
            continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        den = (ys[1] - ys[2]) * (xs[0] - xs[2]) + (xs[2] - xs[1]) * (ys[0] - ys[2])
        if abs(den) < 1e-12:
            continue
        w0 = ((ys[1] - ys[2]) * (gx - xs[2]) + (xs[2] - xs[1]) * (gy - ys[2])) / den
        w1 = ((ys[2] - ys[0]) * (gx - xs[2]) + (xs[0] - xs[2]) * (gy - ys[2])) / den
        w2 = 1 - w0 - w1
        inside = (w0 >= 0) & (w1 >= 0) & (w2 >= 0)
        if not inside.any():
            continue
        z = w0 * depth[a] + w1 * depth[b] + w2 * depth[c]
        iy, ix = (gy[inside] - 0.5).astype(int), (gx[inside] - 0.5).astype(int)
        zi = z[inside]
        front = zi > zbuf[iy, ix]
        if not front.any():
            continue
        iy, ix, zi = iy[front], ix[front], zi[front]
        ww = np.stack([w0[inside][front], w1[inside][front], w2[inside][front]], axis=1)
        if baked:
            tuv = ww @ uv[[a, b, c]]
            tx = np.clip((tuv[:, 0] % 1.0) * (texture.shape[1] - 1), 0, texture.shape[1] - 1).astype(int)
            ty = np.clip((1 - tuv[:, 1] % 1.0) * (texture.shape[0] - 1), 0, texture.shape[0] - 1).astype(int)
            col = texture[ty, tx]
        else:
            col = ww @ vcol[[a, b, c]]
        zbuf[iy, ix] = zi
        image[iy, ix] = col * (0.55 + 0.45 * lit[f])
    out = Image.fromarray(np.clip(image, 0, 255).astype(np.uint8))
    ImageDraw.Draw(out).text((5, 5), title, fill=(255, 255, 255))
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--label", default=time.strftime("%d-%H%M"))
    ap.add_argument("--size", type=int, default=1024, help="the baked texture's width and height")
    a = ap.parse_args()
    folder = ROOT / "reports" / "texture_try" / a.label
    folder.mkdir(parents=True, exist_ok=True)
    comfy = Path((ROOT / "tools" / "comfyui_path.txt").read_text(encoding="utf-8").strip())
    started = jt.start("ComfyUI", jt.COMFY + "/system_stats", [str(comfy / "python_embeded" / "python.exe"), "-s", "ComfyUI/main.py",
                       "--windows-standalone-build", "--disable-auto-launch"] + jt.COMFY_SWITCHES, comfy, folder / "comfyui.log")
    record = {"size": a.size, "ships": []}
    rows = []
    try:
        for name, picture in PICTURES:
            if not picture.exists():
                print("skip    %-7s (no picture)" % name, flush=True)
                continue
            shutil.copyfile(picture, folder / ("%s.png" % name))
            ship = {"name": name, "picture": picture_measure(picture)}
            row = [Image.open(picture).convert("RGB").resize((VIEW, VIEW))]
            for kind in ("corners", "baked"):
                out = folder / ("%s_%s.glb" % (name, kind))
                try:
                    secs = make(picture, out, kind == "baked", a.size, comfy)
                    mesh, colours = surface(out, kind == "baked")
                    ship[kind] = dict(measure(colours), seconds=round(secs, 1), faces=len(mesh.faces))
                    row.append(draw(mesh, kind == "baked", "%s %s %.0f s" % (name, kind, secs)))
                except Exception as e:  # one failure recorded, the round carries on
                    ship[kind] = {"error": "%s: %s" % (type(e).__name__, e)}
                    row.append(Image.new("RGB", (VIEW, VIEW), (60, 20, 20)))
                print("%-7s %-7s %s" % (name, kind, json.dumps(ship[kind])), flush=True)
            print("%-7s picture %s" % (name, json.dumps(ship["picture"])), flush=True)
            record["ships"].append(ship)
            rows.append(row)
            (folder / "record.json").write_text(json.dumps(record, indent=1), encoding="utf-8")
    finally:
        try:
            jt.post(jt.COMFY + "/free", {"unload_models": True, "free_memory": True}, 30)
        except Exception:  # (ComfyUI answers /free with no body: nothing to read, and a ComfyUI it didn't start is left as it was)
            pass
        if started:
            started.kill()
    sheet = Image.new("RGB", (VIEW * 3, VIEW * max(len(rows), 1)))
    for r, row in enumerate(rows):
        for c, tile in enumerate(row):
            sheet.paste(tile, (c * VIEW, r * VIEW))
    sheet.save(folder / "sheet.png")
    print(folder)


if __name__ == "__main__":
    main()
