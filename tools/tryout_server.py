#!/usr/bin/env python3
"""Local pages for Russell's turn with the two try-outs (plan.md): listen to the themes, play the situation.

    python tools/tryout_server.py [--port 8321]      then open http://127.0.0.1:8321/

  /themes     the latest theme try-out (or ?label=night-1): each theme, its three stems playing together in step
              (switch a part off and on: a part lost, a part back), the filters' parts, and a blind test (a part
              plays unnamed; guess its theme). Guesses and notes are saved to reports/theme_try/<label>/ears.json.
  /situation  the situation in text (tools/situation_try.py's Situation, the same game as the terminal), each
              play logged to reports/situation_try/<label>/play_<n>.md and play_<n>.json.

Standard library only; listens on 127.0.0.1 alone. The situation needs Ollama with qwen3.5:9b.
"""
import argparse
import json
import mimetypes
import sys
import threading
import time
import uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

sys.path.insert(0, str(Path(__file__).resolve().parent))
import situation_try  # noqa: E402

mimetypes.add_type("audio/flac", ".flac")

ROOT = Path(__file__).resolve().parent.parent
THEMES = ROOT / "reports" / "theme_try"
SITUATIONS = ROOT / "reports" / "situation_try"
PAGES = Path(__file__).resolve().parent / "tryout_pages"
GAMES: dict = {}  # the last few situations started; older ones dropped
MOST_GAMES = 10
LOCK = threading.Lock()
LABEL = time.strftime("web-%Y%m%d-%H%M")


def theme_folders() -> list:
    return sorted((p for p in THEMES.glob("*") if (p / "report.json").exists()), key=lambda p: p.stat().st_mtime, reverse=True)


def theme_info(label: str) -> dict:
    folders = theme_folders()
    folder = next((f for f in folders if f.name == label), folders[0] if folders else None)
    if folder is None:
        return {"error": "No theme try-out yet: run .venv-audio/Scripts/python tools/theme_try.py first."}
    report = json.loads((folder / "report.json").read_text(encoding="utf-8"))
    ears = folder / "ears.json"
    return {"label": folder.name, "labels": [f.name for f in folders], "themes": report["themes"],
            "report": report, "ears": json.loads(ears.read_text(encoding="utf-8")) if ears.exists() else {"guesses": [], "notes": {}}}


def new_play_paths() -> tuple:
    folder = SITUATIONS / LABEL
    folder.mkdir(parents=True, exist_ok=True)
    n = len(list(folder.glob("play_*.md")))
    return folder / ("play_%d.md" % n), folder / ("play_%d.json" % n)


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args) -> None:  # quiet: only errors
        pass

    def send(self, code: int, body: bytes, kind: str) -> None:
        self.send_response(code)
        self.send_header("Content-Type", kind)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def json(self, data, code: int = 200) -> None:
        self.send(code, json.dumps(data).encode("utf-8"), "application/json")

    def body(self) -> dict:
        n = int(self.headers.get("Content-Length") or 0)
        return json.loads(self.rfile.read(n) or b"{}")

    def do_GET(self) -> None:
        if not self.local():
            self.send(403, b"refused", "text/plain")
            return
        url = urlparse(self.path)
        q = {k: v[0] for k, v in parse_qs(url.query).items()}
        pages = {"/": "index.html", "/themes": "themes.html", "/situation": "situation.html", "/style.css": "style.css"}
        if url.path in pages:
            kind = "text/css" if url.path.endswith(".css") else "text/html; charset=utf-8"
            self.send(200, (PAGES / pages[url.path]).read_bytes(), kind)
        elif url.path == "/api/themes":
            self.json(theme_info(q.get("label", "")))
        elif url.path.startswith("/media/"):
            target = (THEMES / url.path[len("/media/"):]).resolve()
            if THEMES.resolve() not in target.parents or not target.is_file():
                self.send(404, b"not found", "text/plain")
                return
            self.send(200, target.read_bytes(), mimetypes.guess_type(target.name)[0] or "application/octet-stream")
        else:
            self.send(404, b"not found", "text/plain")

    def local(self) -> bool:
        """Only this PC's own pages: the Host must be 127.0.0.1 or localhost (against DNS rebinding)."""
        host = (self.headers.get("Host") or "").rsplit(":", 1)[0]
        return host in ("127.0.0.1", "localhost")

    def do_POST(self) -> None:
        path = urlparse(self.path).path
        # Another web page could post here; a JSON Content-Type makes the browser ask first, and other pages can't send it unasked.
        if not self.local() or (self.headers.get("Content-Type") or "").split(";")[0].strip() != "application/json":
            self.send(403, b"refused", "text/plain")
            return
        try:
            data = self.body()
            if path == "/api/ears":
                self.ears(data)
            elif path == "/api/situation/start":
                self.start(data)
            elif path == "/api/situation/try":
                self.attempt(data)
            else:
                self.send(404, b"not found", "text/plain")
        except Exception as e:  # shown on the page, so a stopped Ollama says so
            self.json({"error": "%s: %s" % (type(e).__name__, e)}, 500)

    def ears(self, data: dict) -> None:
        folder = THEMES / data["label"]
        if folder.resolve().parent != THEMES.resolve() or not folder.is_dir():
            self.json({"error": "no such try-out"}, 404)
            return
        path = folder / "ears.json"
        with LOCK:
            ears = json.loads(path.read_text(encoding="utf-8")) if path.exists() else {"guesses": [], "notes": {}}
            if "guess" in data:
                ears["guesses"].append(dict(data["guess"], at=time.strftime("%Y-%m-%d %H:%M")))
            if "note" in data:
                ears["notes"][str(data["note"]["theme"])] = data["note"]["text"]
            path.write_text(json.dumps(ears, indent=1), encoding="utf-8")
        self.json(ears)

    def start(self, data: dict) -> None:
        with LOCK:
            md, js = new_play_paths()
            md.write_text("# A person playing, in the page\n\n", encoding="utf-8")

        def log(text: str) -> None:
            with open(md, "a", encoding="utf-8") as f:
                f.write(text + "\n")
        game = situation_try.Situation(int(data.get("seed") or time.time() % 100000), log)
        gid = uuid.uuid4().hex
        with LOCK:
            GAMES[gid] = (game, js, threading.Lock())
            while len(GAMES) > MOST_GAMES:
                GAMES.pop(next(iter(GAMES)))
        self.json({"id": gid, "seed": game.seed, "dice": game.dice, "scene": game.scene, "facts": game.facts,
                   "ship": situation_try.SHIP, "steps_to_win": situation_try.STEPS_TO_WIN,
                   "most_tries": situation_try.MOST_TRIES, "log": str(md.relative_to(ROOT))})

    def attempt(self, data: dict) -> None:
        if data.get("id") not in GAMES:
            self.json({"error": "that situation has gone (the server was restarted, or it's old): press New situation"}, 404)
            return
        game, js, own = GAMES[data["id"]]
        text = (data.get("attempt") or "").strip()
        with own:  # one try at a time per situation
            if game.done() or not text:
                self.json({"error": "this situation is over" if game.done() else "type something to try"}, 400)
                return
            turn = game.attempt(text)
            reply = {"turn": turn, "done": game.done()}
            if game.done():
                reply["ending"], reply["sour"] = game.end(), game.steps < situation_try.STEPS_TO_WIN
            js.write_text(json.dumps(game.result(), indent=1), encoding="utf-8")
        self.json(reply)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=8321)
    a = ap.parse_args()
    server = ThreadingHTTPServer(("127.0.0.1", a.port), Handler)
    print("Try-out pages: http://127.0.0.1:%d/  (Ctrl+C to stop)" % a.port)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
