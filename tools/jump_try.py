#!/usr/bin/env python3
"""The jump, timed against 60 seconds (plan.md's Now step): one jump's making done back to back on the live models.

The jump's own making is the new system's text layers and its pictures (plan-details.md, "The 60-second jump");
its star, mood and theme were settled before, in the system behind. So this times, one heavy job at a time:

  1. text:     the layers on qwen3.5:9b (sky, planets, extras, situation, parts of the theme), each told the ones before
  2. switch:   the 9B off the card, Klein on (ComfyUI already running, as in the game)
  3. pictures: each planet's surface and each station or ship's picture on FLUX.2 Klein
  4. rough:    each station or ship made a rough shape (TripoSR, WAISAD's shape server, borrowed for the timing)
  -- the jump ends here; then, outside its 60 s --
  5. theme:    the next system's theme on ACE-Step 1.5 (made in the system before, so not in the jump)
  6. whole:    one ship made whole on TRELLIS.2 (the yard's last stage, and what the flight finishes)

The prompts stand in for the game's (not written yet) with answers of about the size the game will want: what's
measured is the time, not the words. The budget (planets, extras) is code's, as the dice will roll it:
--planets 4 is a typical system, --planets 7 the most the dice give.

    python tools/jump_try.py [--label NAME] [--planets 4] [--extras 2] [--skip theme,whole] [--model qwen3.5:4b] [--keep-loaded]

--keep-loaded leaves the text model on the card beside Klein (ComfyUI keeping its models too), with one picture
painted before the jump, as the game would while the player's in the system: does the card hold both?
        -> reports/jump_try/<label>.json, and a summary printed (into llm-tuning.md by hand)

Needs Ollama running with qwen3.5:9b, ComfyUI at tools/comfyui_path.txt (this PC's own) with Klein and
TRELLIS.2 (WAISAD's), ACE-Step 1.5's files for the theme, and WAISAD's .venv-3d for TripoSR. It starts
ComfyUI and the shape server with no window if they aren't running, and stops what it started.
"""
import argparse
import json
import os
import subprocess
import time
import urllib.request
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "reports" / "jump_try"
OLLAMA = "http://127.0.0.1:11434"
COMFY = "http://127.0.0.1:8188"
SHAPES = "http://127.0.0.1:8199"
MODEL = "qwen3.5:9b"  # --model changes it
WAISAD = Path("C:/Code/Claude/WAISAD")  # the shape server, borrowed for the timing until the yard brings it over
COMFY_SWITCHES = ["--disable-dynamic-vram", "--disable-pinned-memory", "--reserve-vram", "3.0", "--cache-lru", "150", "--disable-smart-memory"]
JUMP_BUDGET_S = 60.0
THEME_SECONDS = 45.0

STAR = "A dim red dwarf (class M), old and steady. The mood the dice gave: mournful."
LAYERS = [
    ("sky", "Describe what's seen far off round this system: the galaxy's band, %(nebulae)s, the light of the star. "
            "Give each a name and its colours.", {"names": "array of strings", "colours": "array of strings", "words": "string"}),
    ("planets", "There are %(planets)d planets. For each, its kind, whether anything lives there, how it looks from orbit "
                "and its name (sometimes a special one).", {"planets": "array of {name, kind, life, look}"}),
    ("extras", "There are %(extras)d stations or ships, and %(moons)s. For each, what it is, who made it, how it looks, "
               "and where it is.", {"extras": "array of {name, what, maker, look, where}"}),
    ("situation", "Something has gone wrong here, using only what's already in the system. Say what, who it hurts, "
                  "and why the wormhole won't open until it's put right.", {"what": "string", "who": "string", "why": "string"}),
    ("parts", "The system's theme is broken into three parts: low, middle and high. For each, which place holds it "
              "and what would bring it back.", {"parts": "array of {part, place, brings_back}"}),
]
PICTURE_ASK = ("Write the image model's prompt for this %s: %s. %s One short paragraph, in \"prompt\".")
PLANET_FRAME = "A square picture of its surface seen straight down from orbit, filling the frame, no planet edge, no stars, no text."
SHIP_FRAME = ("The whole thing on its own, nothing cut off, seen from its front three-quarters at eye level, in soft even light, "
              "on a flat background of one bright colour that's nowhere on it (name the colour): no shadow, no text.")


def post(url: str, body: dict, timeout: float = 600) -> dict:
    req = urllib.request.Request(url, json.dumps(body).encode("utf-8"), {"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read())


def get(url: str, timeout: float = 30) -> bytes:
    with urllib.request.urlopen(url, timeout=timeout) as r:
        return r.read()


def up(url: str) -> bool:
    try:
        get(url, 3)
        return True
    except OSError:
        return False


def ask(question: str, shape: dict, seed: int) -> tuple:
    """One question to the 9B, as the game will ask it (JSON, no thinking): (answer, seconds, load seconds, tokens out)."""
    schema = {"type": "object", "properties": {k: {"type": "string"} if v == "string" else {} for k, v in shape.items()}, "required": list(shape)}
    t0 = time.time()
    reply = post(OLLAMA + "/api/chat", {"model": MODEL, "stream": False, "think": False, "format": schema, "keep_alive": "10m",
                                        "options": {"temperature": 0.7, "seed": seed},
                                        "messages": [{"role": "user", "content": question + "\nAnswer as JSON with: " + json.dumps(shape)}]})
    return (json.loads(reply["message"]["content"]), time.time() - t0, reply.get("load_duration", 0) / 1e9, reply.get("eval_count", 0))


def unload_ollama() -> float:
    t0 = time.time()
    post(OLLAMA + "/api/generate", {"model": MODEL, "keep_alive": 0})
    while json.loads(get(OLLAMA + "/api/ps")).get("models"):
        time.sleep(0.2)
    return time.time() - t0


def start(name: str, ready: str, command: list, cwd: Path, log: Path):
    """A helper server with no window, if it isn't already answering: the process this started, or None."""
    if up(ready):
        return None
    env = dict(os.environ, OMP_NUM_THREADS="4", MKL_NUM_THREADS="4")
    started = subprocess.Popen(command, cwd=cwd, env=env, stdout=open(log, "a", encoding="utf-8"), stderr=subprocess.STDOUT,
                               creationflags=subprocess.CREATE_NO_WINDOW)
    for _ in range(240):
        time.sleep(1)
        if up(ready):
            return started
    started.kill()
    raise RuntimeError("%s didn't answer in 240 s (%s)" % (name, log))


def run_flow(flow: dict, out_node: str, kind: str, path: Path) -> float:
    """One ComfyUI job, waited for, its first output saved: seconds."""
    t0 = time.time()
    pid = post(COMFY + "/prompt", {"prompt": flow})["prompt_id"]
    while True:
        time.sleep(0.3)
        hist = json.loads(get(COMFY + "/history/" + pid))
        if pid in hist:
            break
        if time.time() - t0 > 900:
            raise RuntimeError("no %s in 900 s" % kind)
    outputs = hist[pid]["outputs"].get(out_node, {})
    item = (outputs.get(kind) or [None])[0]
    if item is None:
        raise RuntimeError("ComfyUI made no %s: %s" % (kind, json.dumps(hist[pid].get("status", {}))[:400]))
    path.write_bytes(get(COMFY + "/view?filename=%s&subfolder=%s&type=%s" % (item["filename"], item["subfolder"], item["type"])))
    return time.time() - t0


def paint(prompt: str, seed: int, path: Path) -> float:
    flow = json.loads((ROOT / "tools" / "made" / "klein_api.json").read_text(encoding="utf-8"))
    flow["76"]["inputs"]["value"] = prompt
    flow["77:86"]["inputs"]["noise_seed"] = seed
    flow["78"]["inputs"]["filename_prefix"] = "strings_jump"
    return run_flow(flow, "78", "images", path)


def upload(path: Path) -> str:
    boundary = uuid.uuid4().hex
    body = (("--%s\r\nContent-Disposition: form-data; name=\"image\"; filename=\"%s\"\r\nContent-Type: image/png\r\n\r\n" % (boundary, path.name)).encode()
            + path.read_bytes() + ("\r\n--%s\r\nContent-Disposition: form-data; name=\"overwrite\"\r\n\r\ntrue\r\n--%s--\r\n" % (boundary, boundary)).encode())
    req = urllib.request.Request(COMFY + "/upload/image", body, {"Content-Type": "multipart/form-data; boundary=" + boundary})
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.loads(r.read())["name"]


def whole(picture: Path, path: Path) -> float:
    flow = json.loads((ROOT / "tools" / "made" / "trellis_api.json").read_text(encoding="utf-8"))
    flow["img"]["inputs"]["image"] = upload(picture)
    flow["save"]["inputs"]["filename_prefix"] = "strings_whole/" + path.stem
    t0 = time.time()
    pid = post(COMFY + "/prompt", {"prompt": flow})["prompt_id"]
    while pid not in json.loads(get(COMFY + "/history/" + pid)):
        time.sleep(0.5)
        if time.time() - t0 > 900:
            raise RuntimeError("no whole shape in 900 s")
    return time.time() - t0


THEME_TAGS = "ambient space music, slow, mournful, deep strings and a lonely glass harmonica over a low drone, instrumental"


def theme(path: Path, seed: int, tags: str = THEME_TAGS, bpm: int = 70, key: str = "D minor", seconds: float = THEME_SECONDS) -> float:
    """ACE-Step 1.5 turbo, as ComfyUI's own template has it (audio_ace_step_1_5_split.json), instrumental."""
    flow = {
        "unet": {"class_type": "UNETLoader", "inputs": {"unet_name": "acestep_v1.5_turbo.safetensors", "weight_dtype": "default"}},
        "clip": {"class_type": "DualCLIPLoader", "inputs": {"clip_name1": "qwen_0.6b_ace15.safetensors", "clip_name2": "qwen_1.7b_ace15.safetensors",
                                                             "type": "ace", "device": "default"}},
        "vae": {"class_type": "VAELoader", "inputs": {"vae_name": "ace_1.5_vae.safetensors"}},
        "shift": {"class_type": "ModelSamplingAuraFlow", "inputs": {"model": ["unet", 0], "shift": 3}},
        "text": {"class_type": "TextEncodeAceStepAudio1.5", "inputs": {
            "clip": ["clip", 0], "tags": tags,
            "lyrics": "[Instrumental]", "seed": seed, "bpm": bpm, "duration": seconds, "timesignature": "4", "language": "en",
            "keyscale": key, "generate_audio_codes": True, "cfg_scale": 2.0, "temperature": 0.85, "top_p": 0.9, "top_k": 0, "min_p": 0.0}},
        "neg": {"class_type": "ConditioningZeroOut", "inputs": {"conditioning": ["text", 0]}},
        "empty": {"class_type": "EmptyAceStep1.5LatentAudio", "inputs": {"seconds": seconds, "batch_size": 1}},
        "sample": {"class_type": "KSampler", "inputs": {"model": ["shift", 0], "positive": ["text", 0], "negative": ["neg", 0], "latent_image": ["empty", 0],
                                                        "seed": seed, "steps": 8, "cfg": 1.0, "sampler_name": "euler", "scheduler": "simple", "denoise": 1.0}},
        "decode": {"class_type": "VAEDecodeAudio", "inputs": {"samples": ["sample", 0], "vae": ["vae", 0]}},
        "save": {"class_type": "SaveAudio", "inputs": {"audio": ["decode", 0], "filename_prefix": "strings_theme"}},
    }
    return run_flow(flow, "save", "audio", path)


def text_layers(a, record: dict, step) -> list:
    """The system's layers, each told the ones before; the pictures' prompts after. Returns [(kind, prompt)]."""
    known = [STAR]
    fill = {"planets": a.planets, "extras": a.extras, "moons": "two moons", "nebulae": "one nebula, glowing red"}
    for i, (name, question, shape) in enumerate(LAYERS):
        answer, secs, load, tokens = ask("A system in a space game.\nSo far: %s\n\n%s" % (" ".join(known), question % fill), shape, a.seed + i)
        step("text", name, secs, load=round(load, 1), tokens=tokens)
        known.append("%s: %s" % (name, json.dumps(answer)[:1500]))
    wanted = [("planet surface", "planet %d of the system above" % (n + 1), PLANET_FRAME) for n in range(a.planets)]
    wanted += [("station or ship", "station or ship %d of the system above" % (n + 1), SHIP_FRAME) for n in range(a.extras)]
    prompts = []
    for n, (kind, which, frame) in enumerate(wanted):
        answer, secs, load, tokens = ask("%s\n\n%s" % ("\n".join(known), PICTURE_ASK % (kind, which, frame)), {"prompt": "string"}, a.seed + 50 + n)
        step("text", "prompt: " + which, secs, load=round(load, 1), tokens=tokens)
        prompts.append((kind, str(answer.get("prompt", which))))
    return prompts


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--label", default=time.strftime("%Y%m%d-%H%M"))
    ap.add_argument("--planets", type=int, default=4)
    ap.add_argument("--extras", type=int, default=2)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--skip", default="", help="theme, whole: steps left out")
    ap.add_argument("--model", default=MODEL)
    ap.add_argument("--keep-loaded", action="store_true")
    a = ap.parse_args()
    globals()["MODEL"] = a.model
    skip = set(filter(None, a.skip.split(",")))
    folder = OUT / a.label
    folder.mkdir(parents=True, exist_ok=True)
    record = {"label": a.label, "model": a.model, "keep_loaded": a.keep_loaded, "planets": a.planets, "extras": a.extras, "steps": []}

    def step(stage: str, what: str, secs: float, **more) -> None:
        record["steps"].append(dict({"stage": stage, "what": what, "s": round(secs, 1)}, **more))
        (folder / "record.json").write_text(json.dumps(record, indent=1), encoding="utf-8")
        print("%-9s %-40s %6.1f s %s" % (stage, what[:40], secs, " ".join("%s=%s" % kv for kv in more.items())), flush=True)

    started = []
    try:
        comfy = Path((ROOT / "tools" / "comfyui_path.txt").read_text(encoding="utf-8").strip())
        switches = [s for s in COMFY_SWITCHES if s != "--disable-smart-memory"] if a.keep_loaded else COMFY_SWITCHES
        t0 = time.time()
        proc = start("ComfyUI", COMFY + "/system_stats", [str(comfy / "python_embeded" / "python.exe"), "-s", "ComfyUI/main.py",
                     "--windows-standalone-build", "--disable-auto-launch"] + switches, comfy, folder / "comfyui.log")
        started.append(proc)
        step("setup", "ComfyUI answering (before the jump)", time.time() - t0)
        unload_ollama()
        if a.keep_loaded:
            step("setup", "Klein warmed (before the jump)", paint("a grey test sphere on a flat green background", 0, folder / "warm.png"))
            step("setup", "text model warmed (before the jump)", ask("Say hello.", {"words": "string"}, 0)[1])
        prompts = text_layers(a, record, step)
        if not a.keep_loaded:
            step("switch", "text model off the card", unload_ollama())
        ships = []
        for n, (kind, prompt) in enumerate(prompts):
            path = folder / ("%s_%d.png" % (kind.split()[0], n))
            step("pictures", "%s %d%s" % (kind, n + 1, " (Klein loading)" if n == 0 and not a.keep_loaded else ""), paint(prompt, a.seed + n, path))
            if kind != "planet surface":
                ships.append(path)
        t0 = time.time()
        started.append(start("shape server", SHAPES + "/ready", [str(WAISAD / ".venv-3d" / "Scripts" / "python.exe"),
                             str(WAISAD / "tools" / "made" / "shape_server.py"), "--card", "--half"], WAISAD, folder / "shapes.log"))
        step("switch", "TripoSR loading (kept loaded in the game)", time.time() - t0, in_jump=False)
        for n, path in enumerate(ships):
            t0 = time.time()
            reply = post(SHAPES + "/shape", {"picture": str(path), "out": str(path.with_suffix(".glb"))})
            step("rough", "rough shape %d" % (n + 1), time.time() - t0, ok=reply.get("ok"))
        post(SHAPES + "/rest", {})
        jump = sum(s["s"] for s in record["steps"] if s["stage"] in ("text", "switch", "pictures", "rough") and s.get("in_jump", True))
        record["jump_s"] = round(jump, 1)
        print("\nTHE JUMP: %.1f s of %.0f (%s)\n" % (jump, JUMP_BUDGET_S, "fits" if jump <= JUMP_BUDGET_S else "OVER"), flush=True)
        if "theme" not in skip:
            step("theme", "next system's theme, %.0f s (ACE-Step loading)" % THEME_SECONDS, theme(folder / "theme.flac", a.seed))
            step("theme", "a second theme (loaded)", theme(folder / "theme2.flac", a.seed + 1))
        if "whole" not in skip and ships:
            step("whole", "ship made whole (TRELLIS.2 loading)", whole(ships[0], folder / "whole_0.glb"))
        (folder / "record.json").write_text(json.dumps(record, indent=1), encoding="utf-8")
    finally:
        for proc in started:
            if proc:
                proc.kill()


if __name__ == "__main__":
    main()
