# Setting it up, for an AI assistant

This page is written for an AI coding assistant (Claude Code or similar) that someone has asked to get Sympathetic Strings running on their PC. If you're a person, you can follow [running-it.md](running-it.md) yourself, or hand this page to your assistant: "read ai-setup.md in this repo and set the game up for me".

**The facts are in [running-it.md](running-it.md): every download link, version, file name, folder and command.** Read all of it before doing anything, and take them from there, not from memory and not from this page. This page only adds how to go about it: what to ask first, what order to work in, how to check each step, and when to stop.

## Ask first

Before installing anything, find out and tell the person what you found:

- **Which way they want it.** With stand-in AI (a few minutes, a small download, any PC that runs Godot), or with the real AI (much longer, mostly downloads: running-it.md's table gives the sizes and the disk to allow). Do the stand-in way first either way: the real one builds on it.
- **Whether the PC can do the real way.** It needs Windows and an NVIDIA graphics card. running-it.md says what it was built and tried on. Check with `nvidia-smi` and the free disk space, and say plainly if the PC is smaller than that: it may still work, nobody knows.
- **Where things should go.** The game's folder, and a folder for the AI programs (ComfyUI, ACE-Step) with the disk space above. Don't pick a place without asking.
- **What's already there.** Git, Git LFS, Godot, Ollama, uv, an existing ComfyUI. Use what's installed where its version matches running-it.md; don't install a second copy without saying so.

Ask before each thing that installs a program on the PC or downloads more than a gigabyte, saying what it is and how big. Nothing here needs an account, a key or a payment: if a step asks for one, stop and say so.

## The order

Work through running-it.md top to bottom. Check each step before the next.

1. **The game with stand-in AI** (running-it.md, part 1).
   - Check: after cloning, `git lfs ls-files` lists the two fonts, and the `.ttf` files under `fonts/` are real files of tens of kilobytes or more, not three-line text pointers.
   - Check: the import command finishes. Errors about a font on the very first import are expected; run it a second time and they should be gone.
   - Then start the game with `-- --fake` and ask the person to click through to the ship-building screen (the yard) and launch a ship. You can't see the window: they tell you whether it worked.
   - If they only wanted the stand-in way, you're done.
2. **ComfyUI and its two sets of extra nodes** (part 2, ComfyUI).
   - Check: `ComfyUI\custom_nodes\ComfyUI-GGUF` and `ComfyUI\custom_nodes\waisad_nodes\__init__.py` exist in the portable folder, and the pip install finished without errors.
3. **The models** (part 2, The models). Every file in the table: the biggest downloads.
   - Download one at a time, with a tool that can resume. If Hugging Face says to slow down or refuses, wait as it asks and try a few times, then stop and tell the person what's left: don't hammer it.
   - Check: each file is in the folder the table names, under its exact name, and about the size the table gives. A file far smaller than that is a failed download.
4. **Ollama and its model** (part 2, Ollama).
   - Check: `ollama list` shows the model named in running-it.md.
5. **ACE-Step** (part 2, ACE-Step).
   - Check: `uv sync` and both download commands finished without errors.
6. **The three path files** (part 2, Telling the game where they are).
   - Write them with your file-writing tool, not PowerShell's `>`: plain text, one line, no quotes, no marker at the start.
   - Check: each path in them exists on the disk.
7. **Play** (part 2, Play). Start the game without `--fake` and ask the person to start a new journey and craft a ship, at least as far as the Shape stage. Tell them the waits to expect (running-it.md gives them).

## When something fails

- Read "If it doesn't work" in running-it.md first.
- The game writes everything it asked and made to `logs/run_*.jsonl` in its folder. Read the newest one after the person has tried: a failed picture, model or piece of music is named there with its reason.
- The game runs without any one of the three AI programs (running-it.md says what's missing without each). If one can't be made to work, say so and offer to carry on without it.
- Don't change the game's code to get round a problem, and don't swap in a different model, version or file name: the game looks for exactly those in running-it.md. If the instructions there seem wrong or a link is dead, tell the person; the project's issues page is https://github.com/mtg101/Sympathetic-Strings/issues.

## What to leave alone

- **The person's other programs.** The game starts and stops its own AI servers, with no windows. Don't leave ComfyUI or a music server of your own running: the game uses whatever is already answering on its ports (8188, 8198, 8199), and a stray one confuses it.
- **Only one heavy job fits on the graphics card.** If something else is using the card (another game, another AI program), say so; don't close it yourself.
- **The try-out tools and the tests.** `tools/`, `toolchain.md` and `tests.md` are for building the game. Playing it needs none of them, and nothing under "Not needed".
- **Nothing online while it's played.** The game uses only models on the person's own PC. Don't add a key for any online AI service: it has no use for one.

## When you're done

Tell the person, in a few lines: which way it's set up, where each piece was put, how to start the game next time (the one command, with their real Godot path in it), and anything that didn't work.
