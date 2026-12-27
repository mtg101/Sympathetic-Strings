# Running it yourself

Sympathetic Strings is a personal exploration, not a release: there's no installer, no support, and it changes most days. But it's all here, and this is how to get it going on your own PC. If you use Claude Code (or similar), the easiest way is to ask it to do it for you: [ai-setup.md](ai-setup.md) is written for it.

There are two ways to run it:

| | What you get | What you need |
|---|---|---|
| **1. With stand-in AI** | The whole game to click round, with placeholder pictures, ships and music (a few plain notes) made by code | Git with Git LFS, and Godot. Any PC that runs Godot |
| **2. With the real AI** | Describe a ship, and have it painted and built in 3D on your own graphics card; systems written and painted as you reach them, each with its own music | The above, plus Windows, an NVIDIA card, ComfyUI, Ollama, ACE-Step and about 35 GB of models (allow about 60 GB of disk in all, with the programs and room to unpack them: a rough figure) |

Do the first one first: the second builds on it. Nothing here needs an account, a key or a paid service.

## 1. With stand-in AI

1. Install [Git LFS](https://git-lfs.com) (`git lfs install` once), then clone. GitHub's "Download ZIP" may leave the fonts out, so clone instead:

   ```
   git clone https://github.com/mtg101/Sympathetic-Strings.git
   cd Sympathetic-Strings
   ```

2. Download [Godot 4.7.2](https://github.com/godotengine/godot/releases/tag/4.7.2-stable), the **standard** build (not .NET). There's nothing to install: unzip it anywhere.
3. Import the assets once, then play (`godot` here is the full path of your Godot program; in PowerShell, put `&` before a quoted path):

   ```
   godot --headless --path . --import
   godot --path . -- --fake
   ```

The first import prints a few errors about a font it hasn't imported yet. That's normal, and they don't come back.

This is played on Windows. GitHub runs the tests on Linux with the stand-ins, so it should work there too, but nobody has played it there.

## 2. With the real AI

The game starts and stops the AI servers itself, with no windows. You install the pieces and tell it where they are.

**The PC:** built and tried on one machine only, Windows 11 with an RTX 3080 Ti (12 GB) and 48 GB of memory. Less may work, but hasn't been tried. The game looks for ComfyUI's Windows portable build, so Linux would need code changes.

### ComfyUI

1. Download `ComfyUI_windows_portable_nvidia.7z` from [ComfyUI 0.45.0](https://github.com/Comfy-Org/ComfyUI/releases/tag/v0.45.0) (the version this was built on; TRELLIS.2 uses its built-in nodes) and unzip it. The folder with `python_embeded` and `ComfyUI` in it is the **portable folder** below.
2. In PowerShell, in the portable folder, add the two sets of extra nodes, and `trimesh`, which finishes the 3D models:

   ```powershell
   git clone https://github.com/city96/ComfyUI-GGUF ComfyUI\custom_nodes\ComfyUI-GGUF
   .\python_embeded\python.exe -s -m pip install -r ComfyUI\custom_nodes\ComfyUI-GGUF\requirements.txt trimesh

   mkdir ComfyUI\custom_nodes\waisad_nodes
   curl.exe -L -o ComfyUI\custom_nodes\waisad_nodes\__init__.py https://raw.githubusercontent.com/mtg101/WAISAD/main/tools/made/comfy_nodes/waisad_nodes/__init__.py
   ```

   The second set is one small file from this project's sister, [WAISAD](https://github.com/mtg101/WAISAD). It loads TRELLIS.2 a part at a time so it fits on the card. You don't need the rest of WAISAD.

### The models

Put each file in its folder under `ComfyUI\models` in the portable folder (make the folder if it isn't there). Keep the file names as they are.

| File | Folder | Size | What it does |
|---|---|---|---|
| [flux-2-klein-4b-Q4_K_M.gguf](https://huggingface.co/unsloth/FLUX.2-klein-4B-GGUF/resolve/main/flux-2-klein-4b-Q4_K_M.gguf) | `unet` | 2.6 GB | Paints the pictures |
| [Qwen3-4B-Q4_K_M.gguf](https://huggingface.co/unsloth/Qwen3-4B-GGUF/resolve/main/Qwen3-4B-Q4_K_M.gguf) | `text_encoders` | 2.5 GB | Reads the words for the painter |
| [flux2-vae.safetensors](https://huggingface.co/Comfy-Org/Flux-2-Dev/resolve/main/split_files/vae/flux2-vae.safetensors) | `vae` | 0.3 GB | The painter's |
| [birefnet.safetensors](https://huggingface.co/Comfy-Org/BiRefNet/resolve/main/background_removal/birefnet.safetensors) | `background_removal` | 0.4 GB | Cuts the ship out of its background |
| [trellis_2_int8_convrot.safetensors](https://huggingface.co/Comfy-Org/TRELLIS.2/resolve/main/diffusion_models/trellis_2_int8_convrot.safetensors) | `diffusion_models` | 5.3 GB | TRELLIS.2: turns the picture into a 3D model |
| [dino_v3_vit_l.safetensors](https://huggingface.co/Comfy-Org/TRELLIS.2/resolve/main/clip_vision/dino_v3_vit_l.safetensors) | `clip_vision` | 1.2 GB | TRELLIS.2's |
| [trellis_2_shape_vae_bf16.safetensors](https://huggingface.co/Comfy-Org/TRELLIS.2/resolve/main/vae/trellis_2_shape_vae_bf16.safetensors) | `vae` | 1.1 GB | TRELLIS.2's |
| [trellis_2_texture_vae_bf16.safetensors](https://huggingface.co/Comfy-Org/TRELLIS.2/resolve/main/vae/trellis_2_texture_vae_bf16.safetensors) | `vae` | 0.9 GB | TRELLIS.2's |

Each model has its own licence, on its Hugging Face page.

### Ollama

The storyteller: it writes the random ship a new journey opens on, makes the first choice at the yard's Look, Engines and Movement stages, reads your words into the five takes on how your ship travels and how its wormholes open, and names and words your crew. In flight it names and describes each system you reach, says what's wrong there, judges and tells each thing you try, words the crew's ideas, the talk on the ship's channel, the resonances offered and the captain's log.

1. Install [Ollama](https://ollama.com/download). It runs in the background, and the game talks to it on this PC only (`127.0.0.1:11434`).
2. Fetch the model, about 6 GB:

   ```
   ollama pull qwen3.5:9b
   ```

Without it the game still runs: the yard says a random ship couldn't be written and gives code's plain one, its first choices are left as they stand for you to set, the five takes are the yard's own, and the crew are known by their departments. In flight, systems keep their plain stand-in names, a system's trouble is never worded (every try is judged fair and told in a plain line), and the channel has code's plain lines.

### ACE-Step

The composer: it makes each system's music in three parts, one at a time, so a part can go missing and come back, and each ship's own hum from the Hum you write for it.

1. Install [uv](https://docs.astral.sh/uv/getting-started/installation/), which sets up ACE-Step's own Python.
2. In PowerShell, somewhere with about 20 GB free, fetch [ACE-Step 1.5](https://github.com/ace-step/ACE-Step-1.5)'s own code and its models (the usual set, then the base model the game uses; about 14 GB in all):

   ```powershell
   git clone https://github.com/ace-step/ACE-Step-1.5
   cd ACE-Step-1.5
   uv sync
   .\.venv\Scripts\acestep-download
   .\.venv\Scripts\acestep-download --model acestep-v15-base
   ```

   The folder this makes, `ACE-Step-1.5`, is the **ACE-Step folder** below.

The game starts its own small music server with no window (on this PC only, port 8198; one already answering there is used as it is).

The ports the game uses, all on this PC only: 11434 (Ollama), 8188 (ComfyUI), 8198 (its music server) and 8199 (its own small server that makes the 3D models).

Without ACE-Step the game still runs, with no music and every ship on the same plain hum: the three strings on the console still show which parts are back.

### Telling the game where they are

Make three plain text files in this repo's `tools` folder, one line each. Git ignores them.

| File | What goes in it | For example |
|---|---|---|
| `tools/comfyui_path.txt` | The portable folder | `C:\AI\ComfyUI_windows_portable` |
| `tools/shape_python.txt` | ComfyUI's own Python | `C:\AI\ComfyUI_windows_portable\python_embeded\python.exe` |
| `tools/acestep_path.txt` | The ACE-Step folder | `C:\AI\ACE-Step-1.5` |

### Play

```
godot --path .
```

Start a new journey: the yard opens on a random ship, written for you from a roll of the dice (its fields are greyed out for the moment that takes). Change any of its words (or press **Another ship** for a different one), and press **Craft my ship**: the stages follow, one at a time, with your ship's page filling in beside them. On the PC above, ComfyUI takes about 20 seconds to start, a picture about 6 seconds, and the 3D model about 45 seconds. A new system's music comes about half a minute after you arrive (its very first time, about a minute more while the model's read from the disk).

## Not needed

- **Demucs and TripoSR:** used only by the try-out tools, if at all. Nor ACE-Step's files inside ComfyUI: the game uses ACE-Step's own code.

[toolchain.md](toolchain.md) covers all of these, along with VS Code. For the tests, see [tests.md](tests.md).

## If it doesn't work

- **The yard says why** when a picture or a model can't be made. "No ComfyUI" or "isn't there" means one of the path files is missing or wrong.
- **No music:** the game's log (`logs/run_*.jsonl`) has a `composer_broken` or `system_theme_failed` line saying why: usually `tools/acestep_path.txt` missing or wrong, or the base model not fetched.
- **Path files:** save them as plain UTF-8 or ANSI, with no quotes round the path. Windows PowerShell's `>` adds a marker at the start that can break them, so use a text editor.
- **ComfyUI won't start:** run `run_nvidia_gpu.bat` in the portable folder, and it'll show its errors. A missing model or node is named there too. Close it again before playing: the game uses whatever is already answering on port 8188.
- **Very slow:** the card is probably full. Close anything else using it.
- **Logs:** the game's own are in `logs/` (`run_*.jsonl`: everything asked and made). Godot's are in `%APPDATA%\Godot\app_userdata\Sympathetic Strings\logs`, beside your saved journeys.
