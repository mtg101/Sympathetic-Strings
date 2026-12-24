"""The yard's shape server: TRELLIS.2's whole shape finished for the game (its colours as the game draws them,
turned nose first from the picture it was made from), and TripoSR's rough shapes for the tools that still try them
(the game took TripoSR out of the yard, 24 Dec). Brought over from WAISAD's tools/made/shape_server.py (with
shape.py's stand-in marching cubes and level.py's levelling, and whole.py's TRELLIS.2 shapes), cut down to what
the yard asks: a whole one's finish, a rough shape, rest, ready.

    <a Python with TripoSR> tools/made/shape_server.py [--port 8199] [--card] [--half] [--whole-only]

POST /shape {"picture": <png path>, "out": <glb path>, "turn_deg": d} -> {"ok": true, "seconds": s, "faces": n, "cut", "levelled"}
POST /whole {"made": <ComfyUI's TRELLIS.2 glb>, "out": <glb path>, "picture": <the png it was made from>} -> {"ok": true,
    "faces": n, "turn": deg, "margin": m, "from": "picture", "view_turn", "view_tilt", "outline_fit", ...}: turned nose
    first from the picture (facing_from_picture); "rough": <a rough glb> in its place turns it as that faces
POST /rest {} -> {"ok": true, "card_mb": n}: off the card till the next shape (another model's turn)
GET /ready -> {"ok": true} once it's ready (TripoSR loaded, unless --whole-only: the game's way, a second to start)

The Python is the one named in tools/shape_python.txt (this PC's own, not in git: WAISAD's .venv-3d, which
has torch, rembg, trimesh, PyMCubes and TripoSR's code cloned beside it in .venv-3d/TripoSR, MIT; its weights
from Hugging Face, stabilityai/TripoSR). The game starts it with --card --half (on the graphics card at half
precision: about 0.6 s a shape and 1.1 GB, its working memory handed back after each), no window, and stops
it when it quits. One shape at a time.
"""
import argparse
import contextlib
import json
import math
import os
import struct
import sys
import time
import types
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

import numpy as np
import torch

# TripoSR's code, cloned beside the Python's own folders (<venv>/Scripts/python.exe -> <venv>/TripoSR).
sys.path.insert(0, str(Path(sys.executable).resolve().parent.parent / "TripoSR"))

MAKER = {}


def _stand_in_marching_cubes():
    import mcubes
    module = types.ModuleType("torchmcubes")

    def marching_cubes(volume, threshold):
        verts, faces = mcubes.marching_cubes(volume.detach().cpu().numpy(), threshold)
        # torchmcubes gives (z, y, x); TripoSR swaps them back.
        verts = verts[:, [2, 1, 0]]
        return torch.from_numpy(verts.astype(np.float32)), torch.from_numpy(faces.astype(np.int64))

    module.marching_cubes = marching_cubes
    sys.modules["torchmcubes"] = module



def load(card: bool, half: bool = False, threads: int = 4) -> None:
    if not card:
        torch.set_num_threads(threads)
        if os.name == "nt":
            import ctypes
            ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(), 0x4000)  # below normal
    _stand_in_marching_cubes()
    import rembg
    from tsr.system import TSR
    device = "cuda:0" if card and torch.cuda.is_available() else "cpu"
    model = TSR.from_pretrained("stabilityai/TripoSR", config_name="config.yaml", weight_name="model.ckpt")
    model.renderer.set_chunk_size(8192)
    model.to(device)
    if half and device != "cpu":
        model.half()  # half the card: about 1.1 GB, not 2.1
    MAKER.update(model=model, device=device, half=half and device != "cpu", session=rembg.new_session())


def cut_out(picture):
    """The thing cut out of a bright background by its colour, read from the picture's edges, with soft edges and the
    background's tint taken off them: about 0.1 s. The background may be shaded (darker at the bottom, say): its colour
    is fitted as a smooth change across the picture. None if the edges don't fit one bright colour smoothly shaded
    (a white picture, a busy one): then the cut-out model does it (about 19 s on the processor)."""
    from PIL import Image
    rgb = np.asarray(picture.convert("RGB")).astype(np.float32)
    h, w = rgb.shape[:2]
    ys, xs = np.mgrid[0:h, 0:w]
    border = np.zeros((h, w), bool)
    border[:8], border[-8:], border[:, :8], border[:, -8:] = True, True, True, True

    def terms(x, y):
        x, y = x / w - 0.5, y / h - 0.5
        return np.stack([np.ones_like(x), x, y, x * x, y * y, x * y], axis=-1)

    a, b, edge = terms(xs[border], ys[border]), None, rgb[border]
    use = np.ones(len(edge), bool)
    for _ in range(2):  # fitted, then fitted again without what's far off it (the thing, where it reaches an edge)
        b = np.linalg.lstsq(a[use], edge[use], rcond=None)[0]
        off = np.linalg.norm(edge - a @ b, axis=1)
        use = off < 40
    if use.mean() < 0.8 or np.percentile(off[use], 90) > 25:
        return None
    bg = terms(xs.astype(np.float32), ys.astype(np.float32)) @ b
    mean = bg.reshape(-1, 3).mean(axis=0)
    if mean.max() - mean.min() < 60:
        return None
    far = np.linalg.norm(rgb - bg, axis=2)
    alpha = np.clip((far - CUT_NEAR) / (CUT_FAR - CUT_NEAR), 0.0, 1.0)
    # A shadow on the background is its colour, darker: as bright as SHADE_DARKEST or more, and near its line.
    size = np.maximum(np.linalg.norm(bg, axis=2), 1.0)
    unit = bg / size[:, :, None]
    along = (rgb * unit).sum(axis=2)
    off_line = np.linalg.norm(rgb - along[:, :, None] * unit, axis=2)
    shadow = np.where(along / size >= SHADE_DARKEST, np.clip((off_line - SHADE_NEAR) / (SHADE_FAR - SHADE_NEAR), 0.0, 1.0), 1.0)
    alpha = np.minimum(alpha, shadow)
    # A faint haze left (a deep-coloured shadow drifts off the line as it darkens: Klein's under a hovering ship
    # stayed at 0.14 or less, 24 Dec) is dropped: TripoSR makes a solid disc even of a haze that faint.
    alpha = np.where(alpha < FAINTEST, 0.0, alpha)
    # What's left of a shadow is a patch of its own nowhere solid: dropped (a real loose part, a mast's tip, is solid).
    from scipy import ndimage
    patches, count = ndimage.label(alpha > 0)
    if count > 1:
        solid = np.asarray(ndimage.maximum(alpha, patches, range(1, count + 1))) >= SOLID
        alpha = np.where(np.concatenate([[False], solid])[patches], alpha, 0.0)
    keep = np.maximum(alpha, 1e-3)[:, :, None]
    colour = np.clip((rgb - (1.0 - keep) * bg) / keep, 0, 255)
    return Image.fromarray(np.dstack([colour, alpha * 255.0]).astype(np.uint8), "RGBA")


# How far from the background's colour (0-441) a pixel starts to be the thing, and is all the thing.
CUT_NEAR = 40.0
CUT_FAR = 110.0
# A shadow: at least this bright against the background (a dark trunk is darker), and this far off its colour's line.
SHADE_DARKEST = 0.4
SHADE_NEAR = 15.0
SHADE_FAR = 40.0
# Less opaque than this after the cut is background: a shadow's last haze.
FAINTEST = 0.2
# A patch of its own is part of the thing only if somewhere it's at least this opaque.
SOLID = 0.5


## Poses further than this from how it stands aren't its base (a lighthouse lying on its side).
MOST_TURN = 75.0
## Turned only onto a broad base, and never losing much of its height: a tree on its thin trunk has
## no base (it would land on its trunk and crown, 0.27 to 0.39 of its footprint), and a leaning
## signpost would be laid on its side (a quarter of its height left). Measured 20 Dec against the eye
## on 14 made shapes: buildings, a bench and a market stall landed on 0.50 to 0.93 and kept 0.58 or more.
BROAD_BASE = 0.45
KEEPS_HEIGHT = 0.5


def nearest_pose(mesh):
    """The least turn (a 3x3 rotation) onto the nearest pose it could rest in, and its angle in degrees."""
    poses, _chances = mesh.compute_stable_poses()
    best, best_angle = np.eye(3), 180.0
    for pose in poses:
        # The ground's down (trimesh rests a pose on z 0, z up), in the shape's own frame as it stands now (y up).
        down = pose[:3, :3].T @ np.array([0.0, 0.0, -1.0])
        angle = math.degrees(math.acos(np.clip(-down[1], -1.0, 1.0)))
        if angle < best_angle:
            best, best_angle = _turn(down, np.array([0.0, -1.0, 0.0])), angle
    return best, best_angle


def tilt_of(mesh):
    """The least turn (a 3x3 rotation) onto the base it would fall onto, and its angle in degrees;
    none if that isn't a base (see BROAD_BASE)."""
    best, best_angle = nearest_pose(mesh)
    if best_angle > MOST_TURN or best_angle < 0.5:
        return np.eye(3), 0.0
    turned = mesh.vertices @ best.T
    if _base(turned) < BROAD_BASE or np.ptp(turned[:, 1]) < KEEPS_HEIGHT * np.ptp(mesh.vertices[:, 1]):
        return np.eye(3), 0.0
    return best, best_angle


def _base(v):
    """How much of its footprint (x by z) the shape's lowest 3% of its height covers."""
    low = v[v[:, 1] < v[:, 1].min() + 0.03 * np.ptp(v[:, 1])]
    whole = np.ptp(v[:, 0]) * np.ptp(v[:, 2])
    return float(np.ptp(low[:, 0]) * np.ptp(low[:, 2]) / whole) if whole > 0 else 0.0


def level(mesh) -> float:
    """Turns the mesh onto its base, in place, and stands it on y 0 again. Returns the degrees turned."""
    turn, angle = tilt_of(mesh)
    if angle > 0.5:
        move = np.eye(4)
        move[:3, :3] = turn
        mesh.apply_transform(move)
    return angle


def _turn(a, b):
    """The least rotation taking unit vector a onto unit vector b."""
    a, b = a / np.linalg.norm(a), b / np.linalg.norm(b)
    v, c = np.cross(a, b), float(np.dot(a, b))
    if c < -0.9999:
        return np.diag([1.0, -1.0, -1.0])
    k = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return np.eye(3) + k + k @ k / (1.0 + c)


def rest() -> dict:
    """Off the card while TRELLIS.2 makes a thing whole (one thing's made at a time): TripoSR's weights
    wait in ordinary memory, idle, and go back on the card for the next shape (a fraction of a second)."""
    if "model" not in MAKER:  # (--whole-only, and no rough shape asked for: nothing on the card)
        return {"ok": True, "card_mb": 0}
    if MAKER["device"] != "cpu" and not MAKER.get("resting"):
        MAKER["model"].to("cpu")
        torch.cuda.empty_cache()
        MAKER["resting"] = True
    return {"ok": True, "card_mb": round(torch.cuda.memory_reserved() / 2**20) if MAKER["device"] != "cpu" else 0}


def make(picture: str, out: str, resolution: int = 128, levelling: bool = True, turn_deg: float = 0.0) -> dict:
    import trimesh
    if MAKER.pop("resting", False):
        MAKER["model"].to(MAKER["device"])
    from PIL import Image
    from tsr.utils import remove_background, resize_foreground
    t0 = time.time()
    painted = Image.open(picture)
    cut = cut_out(painted)
    image = resize_foreground(cut if cut is not None else remove_background(painted, MAKER["session"]), 0.85)
    rgba = np.array(image).astype(np.float32) / 255.0
    rgb = rgba[:, :, :3] * rgba[:, :, 3:4] + (1 - rgba[:, :, 3:4]) * 0.5
    halved = torch.autocast("cuda", dtype=torch.float16) if MAKER.get("half") else contextlib.nullcontext()
    with torch.no_grad(), halved:
        codes = MAKER["model"]([Image.fromarray((rgb * 255.0).astype(np.uint8))], device=MAKER["device"])
        mesh = MAKER["model"].extract_mesh(codes, True, resolution=resolution)[0]
    mesh.apply_transform(trimesh.transformations.rotation_matrix(-np.pi / 2, [1, 0, 0]))  # TripoSR's up is z; a .glb's is y
    levelled = level(mesh) if levelling else 0.0  # stood on its base: a picture painted looking down comes out tipped
    # It faces as the picture showed it (towards +z, the picture's right +x); turned so a known view's front is +x.
    mesh.apply_transform(trimesh.transformations.rotation_matrix(np.radians(turn_deg), [0, 1, 0]))
    Path(out).parent.mkdir(parents=True, exist_ok=True)
    mesh.export(out)
    if MAKER["device"] != "cpu":
        torch.cuda.empty_cache()  # its working memory handed back between shapes, for the painter
    return {"ok": True, "seconds": round(time.time() - t0, 1), "faces": len(mesh.faces), "cut": "colour" if cut is not None else "model", "levelled": round(levelled, 1)}


def corner_colours(path: str):
    """The first mesh's COLOR_0 from a .glb, as 0-255 sRGB ([n, 3]); None if it has none. (WAISAD's whole.py:
    trimesh drops COLOR_0 from a mesh that also has a material, so it's read from the file itself.)"""
    data = open(path, "rb").read()
    size = struct.unpack("<I", data[12:16])[0]
    doc = json.loads(data[20:20 + size])
    blob = data[20 + size + 8:]
    try:
        acc = doc["accessors"][doc["meshes"][0]["primitives"][0]["attributes"]["COLOR_0"]]
    except (KeyError, IndexError):
        return None
    view = doc["bufferViews"][acc["bufferView"]]
    kind = {5126: ("<f4", 1.0), 5121: ("<u1", 255.0), 5123: ("<u2", 65535.0)}[acc["componentType"]]
    width = {"VEC3": 3, "VEC4": 4}[acc["type"]]
    start = view.get("byteOffset", 0) + acc.get("byteOffset", 0)
    stride = view.get("byteStride", 0) or np.dtype(kind[0]).itemsize * width
    raw = np.frombuffer(blob, dtype=np.uint8, count=stride * acc["count"], offset=start).reshape(acc["count"], stride)
    values = raw[:, :np.dtype(kind[0]).itemsize * width].copy().view(kind[0]).reshape(acc["count"], width)
    light = np.clip(values[:, :3].astype(float) / kind[1], 0.0, 1.0)
    return np.where(light <= 0.0031308, light * 12.92, 1.055 * light ** (1 / 2.4) - 0.055) * 255.0  # glTF's COLOR_0 is linear light


# A shape this much longer than it's wide (seen from above) has a lengthways axis to put along the ship's.
LENGTHWAYS = 1.3


def _points(mesh, count: int = 4000):
    """Points on a shape's surface, centred and scaled to its longest side: two shapes compared whatever their size."""
    import trimesh
    found, _ = trimesh.sample.sample_surface(mesh, count, seed=1)
    return (found - (mesh.bounds[0] + mesh.bounds[1]) / 2) / max((mesh.bounds[1] - mesh.bounds[0]).max(), 1e-6)


def facing(whole, rough_path: str):
    """The quarter turn (degrees about up) that sets TRELLIS.2's shape the way its rough shape faces, and how much
    better it fits than the next best (0 to 1). TRELLIS.2 sets a thing square to its axes, but not facing the view:
    WAISAD's things came with their front at +z, Russell's whaler (24 Dec) lengthways along x. TripoSR's rough shape
    faces as the picture showed it, the way the game wants (Russell's first flight). A long shape is turned only
    lengthways along the rough's long side (the whaler: nose and tail fit within 2%, its sides 20% worse); nose from
    tail is the closer fit. With no rough shape: half round, WAISAD's +z front to the game's -z."""
    import trimesh
    from scipy.spatial import cKDTree
    if not rough_path or not Path(rough_path).exists():
        return 180, 0.0
    rough = _points(trimesh.load(rough_path, force="mesh", process=False))
    flat = whole.vertices[:, [0, 2]] - whole.vertices[:, [0, 2]].mean(axis=0)
    spread, axes = np.linalg.eigh(np.cov(flat.T))
    turns = [0, 90, 180, 270]
    if math.sqrt(spread[1] / max(spread[0], 1e-9)) >= LENGTHWAYS:
        along_x = abs(axes[0, 1]) >= abs(axes[1, 1])  # its long side along x: a quarter turn puts it along z
        rough_flat = rough[:, [0, 2]] - rough[:, [0, 2]].mean(axis=0)
        r_spread, r_axes = np.linalg.eigh(np.cov(rough_flat.T))
        rough_along_x = abs(r_axes[0, 1]) >= abs(r_axes[1, 1])
        turns = [0, 180] if along_x == rough_along_x else [90, 270]
    near = cKDTree(rough)
    fits = {}
    for turn in turns:
        turned = whole.copy()
        turned.apply_transform(trimesh.transformations.rotation_matrix(math.radians(turn), [0, 1, 0]))
        found = _points(turned)
        fits[turn] = near.query(found)[0].mean() + cKDTree(found).query(rough)[0].mean()
    ranked = sorted(fits, key=fits.get)
    margin = (fits[ranked[1]] - fits[ranked[0]]) / fits[ranked[1]] if len(ranked) > 1 else 1.0
    return ranked[0], float(margin)


# The picture fit's grid: a shape's outline and the picture's both cropped to their boxes and fitted into this square.
FIT = 128
# Outlines within this of the best fit are told apart by their colours.
CLOSE_FIT = 0.03


def picture_cut(picture_path: str):
    """The picture's thing as RGBA: its own transparency if it has one, else cut from its bright background
    (cut_out); None if neither."""
    from PIL import Image
    picture = Image.open(picture_path)
    if picture.mode == "RGBA" and np.asarray(picture.getchannel("A")).min() < 128:
        return picture
    return cut_out(picture)


def _fitted(image, mask):
    """An image (h, w, c) and its mask cropped to the mask's box and fitted into FIT x FIT keeping proportions."""
    from PIL import Image
    ys, xs = np.nonzero(mask)
    if len(xs) == 0:
        return np.zeros((FIT, FIT, image.shape[2])), np.zeros((FIT, FIT), bool)
    crop = image[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    m = mask[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    h, w = m.shape
    s = (FIT - 8) / max(h, w)
    size = (max(1, round(w * s)), max(1, round(h * s)))
    top, left = (FIT - size[1]) // 2, (FIT - size[0]) // 2
    out = np.zeros((FIT, FIT, image.shape[2]))
    out_m = np.zeros((FIT, FIT), bool)
    for c in range(image.shape[2]):
        out[top:top + size[1], left:left + size[0], c] = np.asarray(Image.fromarray(crop[..., c].astype(np.float32)).resize(size))
    out_m[top:top + size[1], left:left + size[0]] = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).resize(size)) > 127
    return out, out_m


def _turned(points, yaw: float, tilt: float):
    """Turned by yaw about up, then tipped by tilt toward a viewer on +z (seen from above for tilt > 0)."""
    a, b = math.radians(yaw), math.radians(tilt)
    ry = np.array([[math.cos(a), 0, math.sin(a)], [0, 1, 0], [-math.sin(a), 0, math.cos(a)]])
    rx = np.array([[1, 0, 0], [0, math.cos(b), -math.sin(b)], [0, math.sin(b), math.cos(b)]])
    return points @ ry.T @ rx.T, rx @ ry


def _seen(points, colours, yaw: float, tilt: float, grid: int = 160):
    """The shape seen straight on from (yaw, tilt), drawn from points on its surface: its colours (nearest point
    to the viewer each pixel) and outline, fitted to FIT."""
    p, _ = _turned(points, yaw, tilt)
    x, y = p[:, 0], -p[:, 1]
    span = max(np.ptp(x), np.ptp(y), 1e-9)
    ix = np.clip(((x - x.min()) / span * (grid - 1)).astype(int), 0, grid - 1)
    iy = np.clip(((y - y.min()) / span * (grid - 1)).astype(int), 0, grid - 1)
    order = np.argsort(p[:, 2])  # farthest first: the nearest written last
    image = np.zeros((grid, grid, 3))
    mask = np.zeros((grid, grid), bool)
    image[iy[order], ix[order]] = colours[order]
    mask[iy, ix] = True
    from scipy import ndimage
    closed = ndimage.binary_closing(mask, iterations=2)
    filled = ndimage.grey_dilation(image, size=(3, 3, 1))
    image = np.where(mask[..., None], image, filled)
    return _fitted(image, closed)


# A pixel this colourful (its brightest channel less its dimmest, 0-1) is a landmark: an engine, a stripe, a glow.
LANDMARK = 0.2
# A picture pixel stands for a landmark if each channel is within this of it.
LIKE = 0.25


def _colour_miss(want, want_mask, got, got_mask) -> float:
    """How far a view's colours are from the picture's, 0 to 1. Where the shape has colourful places (landmarks), how
    far each lands from the nearest picture pixel of its colour, as a share of the grid (1 if none is near its
    colour): a white needle's small blue engine at the wrong end must lose, a few pixels out costing little
    (24 Dec: by plain colour, and by coarse blocks, its two ends scored alike or the wrong way, the cut's leftover
    green shadow standing in for blue). The shape's landmarks, not the picture's: that shadow is nowhere on the
    shape. With no landmarks (a silver sphere), the plain colour difference where both are."""
    marks = got_mask & ((got.max(axis=2) - got.min(axis=2)) > LANDMARK)
    if marks.sum() < 10:
        both = want_mask & got_mask
        return float(np.abs(got[both] - want[both]).mean()) if both.sum() > 50 else 9.0
    found = np.argwhere(want_mask)
    found_colour = want[want_mask]
    at = np.argwhere(marks)
    colour = got[marks]
    rng = np.random.default_rng(1)
    if len(at) > 400:
        pick = rng.choice(len(at), 400, replace=False)
        at, colour = at[pick], colour[pick]
    if len(found) > 4000:
        pick = rng.choice(len(found), 4000, replace=False)
        found, found_colour = found[pick], found_colour[pick]
    alike = (np.abs(colour[:, None, :] - found_colour[None, :, :]) < LIKE).all(axis=2)
    gaps = np.linalg.norm(at[:, None, :] - found[None, :, :], axis=2) / FIT
    nearest = np.where(alike, gaps, 1.0).min(axis=1)
    return float(np.minimum(nearest, 1.0).mean())


def facing_from_picture(whole, colours, picture_path: str):
    """The quarter turn (degrees about up) that sets TRELLIS.2's shape nose first, read from the picture it was made
    from, and how sure (the colour fit's margin over the next view, 0 to 1). TRELLIS.2 sets a thing square to its
    axes but at any quarter turn (the needle came lengthways along z, the whale along x, 24 Dec). The view the
    picture shows is found by fitting the shape's outline to the picture's at turns of 10 degrees and tilts of 0 to
    30; outlines can't tell a ship seen from its front right from one seen from its back right, so among the outlines
    within CLOSE_FIT of the best, the view whose colours best match the picture's wins. Klein paints a ship from its
    front three-quarters, so the nose is the end toward the viewer: along its long side if it's LENGTHWAYS long, else
    whichever square side faces the viewer most. None if the picture can't be cut out."""
    import trimesh
    cut = picture_cut(picture_path)
    if cut is None:
        return None
    rgba = np.asarray(cut).astype(np.float32)
    want, want_mask = _fitted(rgba[..., :3] / 255.0, rgba[..., 3] > 127)
    points, faces = trimesh.sample.sample_surface(whole, 30000, seed=1)
    tri = whole.faces[faces]
    shade = colours[tri].mean(axis=1) / 255.0
    centred = points - points.mean(axis=0)
    fits = {}
    for yaw in range(0, 360, 10):
        for tilt in (0, 10, 20, 30):
            _, got_mask = _seen(centred, shade, yaw, tilt)
            fits[(yaw, tilt)] = (want_mask & got_mask).sum() / max(1, (want_mask | got_mask).sum())
    best = max(fits.values())
    close = [k for k in fits if fits[k] >= best - CLOSE_FIT]
    misses = {k: _colour_miss(want, want_mask, *_seen(centred, shade, *k)) for k in close}
    ranked = sorted(misses, key=misses.get)
    view = ranked[0]
    # the views on the far side of the ship from the chosen one: the fit's margin over the nearest of them
    other = [k for k in ranked[1:] if abs(((k[0] - view[0]) + 180) % 360 - 180) > 60]
    margin = (misses[other[0]] - misses[view]) / max(misses[other[0]], 1e-9) if other else 1.0
    _, spin = _turned(np.zeros((1, 3)), *view)
    toward = spin.T @ np.array([0.0, 0.0, 1.0])  # the viewer's direction in the shape's own frame
    flat = whole.vertices[:, [0, 2]] - whole.vertices[:, [0, 2]].mean(axis=0)
    spread = np.ptp(flat, axis=0)
    sides = [np.array([1, 0]), np.array([-1, 0]), np.array([0, 1]), np.array([0, -1])]  # +x, -x, +z, -z
    seen = {}
    if max(spread) / max(min(spread), 1e-9) >= LENGTHWAYS:
        along_x = spread[0] > spread[1]
        sides = sides[:2] if along_x else sides[2:]
        # Seen straight on, a ship alike on both sides gives the same outline from its front three-quarters as from
        # its back three-quarters the other side (the whale came tail first, 24 Dec): only perspective tells them
        # apart, the nearer end drawn bigger. Both drawn as a camera would, the closer fit kept.
        twin = np.array([-toward[0], -toward[1], toward[2]]) if along_x else np.array([toward[0], -toward[1], -toward[2]])
        near = {}
        for name, way in (("view", toward), ("twin", twin)):
            got_mask = _seen_near(centred, way)
            near[name] = (want_mask & got_mask).sum() / max(1, (want_mask | got_mask).sum())
        if near["twin"] > near["view"]:
            toward = twin
        seen = {"perspective_fit": round(float(max(near.values())), 3), "perspective_margin": round(float(abs(near["view"] - near["twin"])), 3)}
    nose = max(sides, key=lambda s: s[0] * toward[0] + s[1] * toward[2])
    turn = {(1, 0): 90, (-1, 0): 270, (0, 1): 180, (0, -1): 0}[tuple(int(v) for v in nose)]  # the nose turned to the game's -z
    return turn, float(margin), {"view_turn": view[0], "view_tilt": view[1], "outline_fit": round(float(fits[view]), 3), **seen}


# How far a camera stands from the ship, in the ship's longest sides, for the perspective check: about a 50 mm
# lens's look at a model filling the frame.
CAMERA_AWAY = 2.5


def _seen_near(points, toward, grid: int = 160):
    """The shape's outline as a camera CAMERA_AWAY off in the direction toward sees it (perspective), fitted to FIT."""
    size = max(np.ptp(points, axis=0).max(), 1e-9)
    toward = toward / max(np.linalg.norm(toward), 1e-9)
    camera = toward * size * CAMERA_AWAY
    forward = -toward
    up = np.array([0.0, 1.0, 0.0])
    right = np.cross(forward, up)
    if np.linalg.norm(right) < 1e-6:
        right = np.array([1.0, 0.0, 0.0])
    right /= np.linalg.norm(right)
    up = np.cross(right, forward)
    rel = points - camera
    depth = np.maximum(rel @ forward, 1e-6)
    x, y = (rel @ right) / depth, -(rel @ up) / depth
    span = max(np.ptp(x), np.ptp(y), 1e-9)
    ix = np.clip(((x - x.min()) / span * (grid - 1)).astype(int), 0, grid - 1)
    iy = np.clip(((y - y.min()) / span * (grid - 1)).astype(int), 0, grid - 1)
    mask = np.zeros((grid, grid), bool)
    mask[iy, ix] = True
    from scipy import ndimage
    mask = ndimage.binary_closing(mask, iterations=2)
    return _fitted(np.zeros((grid, grid, 1)), mask)[1]


def finish(made: str, out: str, rough: str = "", picture: str = "") -> dict:
    """TRELLIS.2's shape as ComfyUI saved it, put in TripoSR's form: its corners' colours as the game draws them
    (ComfyUI's PaintMesh writes them in linear light, TripoSR's as painted), and turned to face as its picture
    shows it (facing_from_picture), or as an older rough shape does (facing) when there's no picture."""
    import trimesh
    mesh = trimesh.load(made, force="mesh", process=False)
    own = corner_colours(made)
    if own is None or len(own) != len(mesh.vertices):
        return {"ok": False, "error": "no corner colours in %s" % made}
    whole = trimesh.Trimesh(vertices=mesh.vertices, faces=mesh.faces, vertex_normals=mesh.vertex_normals, process=False)
    seen = {}
    read = facing_from_picture(whole, own, picture) if picture and Path(picture).exists() else None
    if read is not None:
        turn, margin, seen = read
        seen["from"] = "picture"
    else:
        turn, margin = facing(whole, rough)
        seen["from"] = "rough" if rough and Path(rough).exists() else "none"
    whole.apply_transform(trimesh.transformations.rotation_matrix(math.radians(turn), [0, 1, 0]))
    whole.visual = trimesh.visual.ColorVisuals(whole, vertex_colors=np.column_stack([own, np.full(len(own), 255.0)]).astype(np.uint8))
    Path(out).parent.mkdir(parents=True, exist_ok=True)
    whole.export(out)
    return {"ok": True, "faces": len(whole.faces), "turn": turn, "margin": round(margin, 3), **seen}


class Handler(BaseHTTPRequestHandler):
    def _reply(self, body: dict, code: int = 200) -> None:
        data = json.dumps(body).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):  # noqa: N802
        self._reply({"ok": bool(MAKER.get("ready"))})

    def do_POST(self):  # noqa: N802
        try:
            asked = json.loads(self.rfile.read(int(self.headers.get("Content-Length", 0))))
            if self.path == "/rest":
                self._reply(rest())
            elif self.path == "/whole":
                self._reply(finish(asked["made"], asked["out"], asked.get("rough", ""), asked.get("picture", "")))
            else:
                if "model" not in MAKER:  # (started --whole-only: TripoSR loaded on its first shape)
                    load(MAKER["card"], MAKER["half"], MAKER["threads"])
                self._reply(make(asked["picture"], asked["out"], int(asked.get("resolution", 128)), bool(asked.get("level", True)), float(asked.get("turn_deg", 0.0))))
        except Exception as e:  # anything wrong goes back as the reply, and the server carries on
            self._reply({"ok": False, "error": "%s: %s" % (type(e).__name__, e)})

    def log_message(self, *args):
        pass


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=8199)
    ap.add_argument("--card", action="store_true")
    ap.add_argument("--half", action="store_true", help="on the card at half precision: about 1.1 GB")
    ap.add_argument("--threads", type=int, default=4, help="on the processor: how many of its cores")
    ap.add_argument("--whole-only", action="store_true", help="the game's: only /whole wanted, TripoSR not loaded unless /shape asks")
    a = ap.parse_args()
    MAKER.update(card=a.card, half=a.half, threads=a.threads)
    if not a.whole_only:
        load(a.card, a.half, a.threads)
    MAKER["ready"] = True
    print("shape server ready on %d (%s)" % (a.port, MAKER.get("device", "whole only")), flush=True)
    HTTPServer(("127.0.0.1", a.port), Handler).serve_forever()



if __name__ == "__main__":
    main()
