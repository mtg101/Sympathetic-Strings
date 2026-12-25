# Sympathetic Strings: Toolchain

The tools Sympathetic Strings needs on a Windows PC, how they're set up, and how the repo and GitHub are configured. Testing is in [tests.md](tests.md). Only want to play it? [running-it.md](running-it.md) is the short way.

| Tool | What it's for | Version |
|---|---|---|
| Godot | Engine and editor (GDScript) | 4.7.2, **standard** build (not .NET) |
| Ollama | Runs the local models over HTTP (127.0.0.1:11434) | Latest |
| `qwen3.5:9b` | The storyteller, untrained (golden rule 5); in the yard now, picking each picture's background (24 Dec) | through Ollama |
| ComfyUI, ACE-Step 1.5 | Only the first try-outs' music (`tools/theme_try.py`); the game uses the row below. MIT licence. Comfy-Org's repackaged files (`Comfy-Org/ACE-Step-1.5` on Hugging Face): `acestep_v1.5_turbo` in `models/diffusion_models`, `qwen_0.6b_ace15` and `qwen_1.7b_ace15` in `models/text_encoders`, `ace_1.5_vae` in `models/vae` (about 10 GB in all) | 1.5 turbo, timed 24 Dec 2026 |
| ACE-Step 1.5's own code | Each ship's hum (one part, looped) and each system's theme in the game, made a part at a time (lego: base model only, not in ComfyUI) by `tools/made/music_server.py`, which the game starts in ACE-Step's own Python (`scripts/ai/ace_composer.gd`, port 8198). MIT licence. `git clone https://github.com/ace-step/ACE-Step-1.5` beside ComfyUI, its folder in `tools/acestep_path.txt` (this PC's own, not in git); `uv sync` (uv from `py -m pip install --user uv`; it fetches Python 3.12 and PyTorch 2.7.1 for CUDA 12.8), then `.venv\Scripts\acestep-download` and `acestep-download --model acestep-v15-base` (about 14 GB in `checkpoints/`). Run `tools/layer_try.py` with its `.venv\Scripts\python` | base, in the game since 25 Dec 2026 (5 s to load once the disk has it, 53 s the very first time; about 5 s a part) |
| ComfyUI, FLUX.2 Klein, TripoSR, TRELLIS.2 | Pictures and 3D models, as in WAISAD (the same ComfyUI, its folder in `tools/comfyui_path.txt`, this PC's own; `tools/made/` holds WAISAD's Klein and TRELLIS.2 recipes and its shape server, cut down (`shape_server.py`; `--whole-only` for the yard, finishing TRELLIS.2's shapes without loading TripoSR), run in the Python named in `tools/shape_python.txt`, this PC's own (WAISAD's `.venv-3d`, which has TripoSR's code beside it); `tools/jump_try.py` borrows WAISAD's shape server and `.venv-3d` for TripoSR) | Klein and TRELLIS.2 in the yard since 24 Dec (`scripts/ai/comfy_painter.gd`, `trellis_shaper.gd`, `trellis_whole.gd`); TripoSR tried there and taken out (24 Dec), used now only by the tools; TRELLIS.2's nodes (`WaisadTrellis2Stage` among them) are WAISAD's, in the shared ComfyUI |
| Kokoro 82M | The ship's voice, on the processor so the card stays free | when the voice is next |
| whisper.cpp | Speaking to the ship | when the voice is next |
| Python | Tools: tests, try-outs, the plan check, the LFS check | 3.12+, with a `.venv` for gdtoolkit |
| gdtoolkit | `gdlint` | pinned in `tools/requirements.txt` (Dependabot keeps it current) |
| Git and Git LFS | Version control; LFS for models, music and other big files | Git LFS 3.x |
| GitHub CLI (`gh`) | Dependabot merges, reading runs, repo settings | `C:\Program Files\GitHub CLI\gh.exe` |
| VS Code | Editing, tasks, F5 to play | with the Godot Tools extension, its Godot set in `.vscode/settings.json` (this PC's own, not in git) |

The models and tools shared with WAISAD are the same installs: nothing needs downloading twice.

## Setting up

1. **Godot:** install 4.7.2 (standard) and put the full path of its console `.exe` in `tools/godot_path.txt` (one line; this PC's own, not in git).
2. **Ollama:** install it, then `ollama pull qwen3.5:9b`.
3. **Python tools:** `python -m venv .venv`, then `.venv\Scripts\pip install -r tools/requirements.txt`.
4. **The audio try-out** (only for `tools/theme_try.py`): its own Python, `.venv-audio` (not in git): `py -3.14 -m venv .venv-audio`, then `.venv-audio\Scripts\pip install torch torchaudio --index-url https://download.pytorch.org/whl/cu130` and `.venv-audio\Scripts\pip install numpy scipy soundfile demucs` (about 3 GB; Demucs fetches its htdemucs weights, about 80 MB, on first use). To listen to and play the try-outs: `python tools/tryout_server.py` (the plain Python, standard library only), then http://127.0.0.1:8321/.
5. **Git LFS:** `git lfs install` once per PC.
6. **VS Code:** put `{"godotTools.editorPath.godot4": "<Godot's .exe>", "godotTools.lsp.headless": true}` in `.vscode/settings.json` (this PC's own). F5 then plays the game (assets imported first, `tools/import.bat`); "Straight into a system" opens a test galaxy that's never saved.
7. **Check:** `python tools/run_tests.py` should end PASSED.

**When a run goes wrong:** Godot's own log of each run (script errors and all) is in `%APPDATA%\Godot\app_userdata\Sympathetic Strings\logs`, the newest 30 kept (`project.godot`; the default 5 lost a played run among a test run's); the game's own run log is `logs/run_*.jsonl`.

## The repo and GitHub

- **Repo:** [mtg101/Sympathetic-Strings](https://github.com/mtg101/Sympathetic-Strings), public. Wiki and projects off; issues on.
- **Licences:** code under GPL-3.0 ([LICENSE](LICENSE)); documentation and original creative work under CC BY-SA 4.0 ([LICENSE-ASSETS.md](LICENSE-ASSETS.md)).
- **Security, all of GitHub's free protections on** (23 Dec 2026): Dependabot alerts and security updates, secret scanning and push protection, private vulnerability reporting, and code scanning's default setup (CodeQL, which finds the Python tools and gdUnit4's few C# files to scan; GDScript isn't a language it knows). Secret scanning's generic patterns and validity checks aren't free, so they're off.
- **Dependabot** (`.github/dependabot.yml`) opens one grouped pull request a week each for GitHub Actions and the Python tools; these are the only pull requests (see CLAUDE.md for how they're handled).
- **Tests on GitHub:** `.github/workflows/tests.yml`, on every push to `main` and on Dependabot's pull requests. Godot's version there is pinned to the same as the PC's.
- **Devlog:** GitHub Pages from `docs/` on `main`, at https://mtg101.github.io/Sympathetic-Strings/.
- **Git LFS:** big files go through LFS (`.gitattributes`), except the devlog's media (Pages can't serve LFS) and `addons/`. `tools/lfs_size.py` says what a push would add; the 10 GB free allowance is per account, shared with WAISAD and KTBT.
