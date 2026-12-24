# Sympathetic Strings: Testing

How Sympathetic Strings is tested: what's checked automatically, what needs the live model, and what still needs a person. Setting up the tools is in [toolchain.md](toolchain.md).

## The approach

Code owns the facts, the dice and the map (golden rule 3), so those are what the tests protect. Two habits from KTBT and WAISAD make that possible:

- **The fake AI and seeds everywhere.** Every random choice comes from a seeded generator, and the fake makers (`scripts/ai/`: words, painter, shaper) answer in code, so the whole game runs with no graphics card and gives the same output for the same input. That's what lets GitHub run the tests.
- **Logs as evidence.** Each run logs what the AI was asked and answered and what was made, so a log alone shows what happened.

## Running them

- **`python tools/run_tests.py`** (or VS Code's Run Test Task): the plan check, lint (`gdlint`), Godot's asset import, then every gdUnit4 test headless. One PASSED or FAILED at the end with the failures, a line in `reports/test_runs.log`, then the Git LFS line (`tools/lfs_size.py`; it never fails the tests).
  - `--llm` sets `STRINGS_LLM=1` for live tests against local Ollama (none yet); test file names run just those files.
  - Godot comes from `tools/godot_path.txt`; gdlint from `.venv`.
- **GitHub** runs the same on every push to `main` and on Dependabot's pull requests (`.github/workflows/tests.yml`): a lint job (gdlint and the plan check), and a test job (the gdUnit4 action, Godot 4.7.2, the project's own gdUnit4). LFS files come through a cache. The test report is kept with the run, not posted back as a check run (GitHub currently breaks that, found in KTBT).

## The layers

| Layer | Where | What it checks | Needs Ollama? | GitHub? |
|---|---|---|---|---|
| **Unit** | `tests/unit/` | The run log; seeded randomness; saves (read back whole, newest first, a half-written save still loads, a broken one skipped, delete takes the made things and never reaches outside the saves); the galaxy's dice (same seed same galaxy, budgets kept over 200 seeds, orbits outward, star classes and binaries turn up, reloaded from JSON placed the same, the band about the same way everywhere); flying (time from distance within limits, stops short, swings wide of the star, arrives); the options kept; a game in words; the Esc menu's buttons in each place, its options page, pausing; the ship's parts and glow; a hover is a card with its heading and words, belonging to the nearest control with words (Godot's own tooltip never shows). | No | Yes |
| **Screens** | `tests/unit/test_screens.gd` | Headless: the title screen with no journeys, the latest five and All journeys, two-click delete; the yard's fields into a ship; a new game saved at once; a system built from the game, the system map sending the ship there, arriving and saved; a wormhole found shut; the galaxy map with home and its blanks. Moving between scenes, and what's drawn, aren't tested | No | Yes |
| **Screenshots** | `tools/take_shots.sh`, the `screenshots` job in `.github/workflows/tests.yml` | On GitHub only, every push: a picture of the title, the yard, a system and its two maps, taken on a virtual screen (Linux, Xvfb, software OpenGL, Godot's Compatibility renderer: no window anywhere, no graphics card). Kept with the run 14 days; `python tools/shots.py` fetches the latest into `reports/shots/`. Fails only if a picture isn't taken: they're for looking at, not compared. Glow and lighting come out plainer than the game's Forward+ | No | Yes |
| **Words field** | `tests/unit/test_words_field.gd` | Headless: words kept to one paragraph within the limit; opened over the screen (in its CanvasLayer) and closed by Enter keeping the words; the count warns near the limit; the yard's fields have their limits | No | Yes |
| **Ship sheet** | `tests/unit/test_ship_sheet.gd` | Headless: an older ship's features all kept, the first as its keynote; an up-to-date ship left alone; an older save upgraded when read; double-edged in words; the keynote explained on hover in the yard and the Ship panel; the Ship panel showing the sheet, keynote and resonances and closing (in a test saves folder) | No | Yes |
| **Camera views** | `tests/unit/test_camera_views.gd` | Headless: C goes through every view and back to Free; Chase sits behind the ship; Shoulder looks the way the ship points; Fly-by waits ahead by the ship's speed and cuts ahead once passed; the player's hand takes the view back to Free without a jump; the system screen has a button for each view and remembers the pick (in a test settings file and saves folder, never the player's) | No | Yes |
| **Sound** | `tests/unit/test_sound.gd` | Headless: a ship without its own hum hums the generic one, with one hums that; the hum never goes past full scale; its pitch and overtones keep changing; the title hums the generic hum; the hum's level on its own bus; everything quiet behind another window unless that's off; a click or key proves the window's in front; the first focus-out after launching behind is it coming forward. What it sounds like isn't tested | No | Yes |
| **Map view** | `tests/unit/test_map_view.gd` | Headless: zooming keeps the point under the mouse still and stays within its limits; turning goes round the screen's middle; a click is left for picking, a drag is the view's | No | Yes |
| **Layout** | `tests/unit/test_layout.gd` | Headless, at the game's own size (1600 by 900; Godot lays controls out with no window): each screen (the title, with All journeys open too; the yard; a system, with the menu open, the options page open, and with each map open, its Back button in the top right corner and closing it, and the status panel hidden under it; and the Ship panel) has nothing sticking off the screen, no label squeezed so its words wrap mid-word, no one-line field or button over 80 pixels tall. Anything scrolled out of sight in a list is skipped. Catches the yard's "but" squeezed to a letter a line, and the maps' titles the same (both 24 Dec; the maps' found by the first pictures); doesn't see colours, the sky or the 3D | No | Yes |
| **Makers** | `tests/unit/test_makers.gd` | Headless, on the fakes: a question with no answer of its own gets every field empty, one with its own answer shaped to its schema, scripted replies first and one that isn't JSON not ok; one job on the card at a time, the model before let go when it changes hands, the shaper's two stages two models; a picture is a PNG, the same ask the same picture, coloured by its reference; models are GLB files read back with their meshes; stopping drops the jobs waiting; past eight waiting, an ask is refused at once; every ask and answer in the run log | No | Yes |
| **Lint** | `gdlintrc` | GDScript style and static checks (lines up to 160) | No | Yes |
| **The plan kept whole** | `tools/plan_check.py`, with the lint | Outside the plan (and the devlog, which is history) its steps are named, never numbered; every link into `plan.md` still finds its heading. Its `--hook` is Claude Code's commit gate (`.claude/settings.json`): a commit without `plan.md` is refused unless its message says "Plan unchanged: <why>" | No | Yes |

## What still needs a person

- Whether it's fun, whether systems feel different, whether a part coming back feels good: judged by Russell in play, with Claude reading blind where it helps.
