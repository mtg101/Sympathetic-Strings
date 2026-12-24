# Sympathetic Strings: Architecture

How what's built works. What the game is meant to be is in [concept.md](concept.md); what's still to build in [plan.md](plan.md).

The basic game is built, with no AI in it yet: the title screen, the yard and a system to fly about, with code's dice for the galaxy. The AI's layers go into it next.

## What's built

- **The run log** (`scripts/util/run_log.gd`): one JSON object per line, one file per run, in `logs/` from the editor and the tests, in the user folder in an exported game. Everything the AI is asked and answers goes in it, so a log alone shows what happened. Watchers get each line on the main thread.
- **Seeded randomness** (`scripts/util/seeded_rng.gd`): every random choice comes from a generator made from the voyage's seed and a name saying what it's for ("system:3/planets"), so the same seed always gives the same galaxy, and a new use of randomness doesn't shift the others. The hashing is FNV-1a, the same on every platform and Godot version. This is where code's dice (golden rule 3) start.

- **The Game autoload** (`scripts/game.gd`): the open game (a dictionary, saved as JSON), moving between the three scenes, autosave (`save()` on every arrival; closing the window saves before quitting). Adds the game's own inputs (M or View: the system map; G or Y: the galaxy map). Started by hand (F5) it brings its window to the front: made stay-on-top for 0.6 s and asked, and when Windows still refuses (F5 starts Godot from VS Code's background helper), a hidden PowerShell holds Alt for a moment and hands the front over (the taskbar flashes if even that fails; `to_front` in the run log says which); started with `-- --quiet`, `--behind` or `--minimized` (tools/launch_quietly.py's runs) it stays where it was put. `-- --shot=<file>` saves a picture of the screen after 4 s and quits; the system scene's `-- --open=system_map` (or `galaxy_map`) opens that map at once (both for `tools/take_shots.sh`).
- **Saves** (`scripts/save/save_store.gd`, as KTBT's): one JSON file per game in `user://saves/`, written to `.tmp` and swapped in; what was made for a game kept in `<id>_made/` beside it and deleted with it. A game: `{version, id, seed, created, last_played, ship, galaxy, where, jumps}`.
- **The galaxy's dice** (`scripts/galaxy/galaxy.gd`): a new game's seed makes the galaxy: its band's direction (the same from every system), and the home system: its star (classes M to O by weight, one in five with a cooler companion), 2 to 7 planets (sizes and widening orbits; the outer ones sometimes giants), sometimes an asteroid belt, 1 to 3 wormholes beyond the planets (each `to: ""` until taken), and its sky (how thick the stars). Each roll from the seed and a name (`system:0/planets`), so adding a roll never shifts the others. Planets are grey with stand-in names ("Home II") until the AI's layers. Each star class's meaning in a line (`CLASS_NOTES`, real astronomy kept by code), shown by `star_notes` as the status panel's hover.
- **The sky** (`shaders/starfield.gdshader`, set up by `scripts/space/space_backdrop.gd`): three layers of stars coloured by temperature on a grid over the sky, thicker in the band; the band a gaussian strip of noise with dark dust lanes; a little glow, and a faint fill light.
- **The generic ship** (`scripts/ship/generic_ship.gd`): plain meshes (hull, nose, cockpit, wings, fin, two engines), the glow rising with thrust. Faces -Z.
- **Sound** (`scripts/sound/`): the ship's hum (`ship_hum.gd`) made by code as it plays from a few numbers (no file), never a steady tone: three voices a little out of tune beating slowly, the pitch wandering about 1%, each overtone swelling on its own cycle, the whole breathing on three cycles that never line up (7, 11, 17 s), the top softened, a breath of noise under it; the slow values worked out every 64 samples and eased between, kept by Game so it carries on between screens: the title and the yard use `GENERIC`, a journey `for_ship` (the ship's `hum_sound` once made, the generic hum till then), louder and higher under thrust. On its own "Hum" bus, made by `settings.gd` with its level. Quiet in the background (`background_quiet.gd`, from KTBT): Game hears the window's focus (a click or key proves it's in front; launched behind, it starts quiet and its first focus-out is it coming forward) and sets `Settings.behind`; the master bus is muted while behind if the option's on. `sound_front` in the run log.
- **The view** (`scripts/space/orbit_camera.gd`): round a target, dragged or the right stick (dragging down lifts the view over the ship), zoomed by wheel or triggers (4 to 90 units; a notch a quarter closer, the triggers three times a second), eased; turning speed, zoom speed and swapped up and down from the options. The mouse over anything on screen that takes it (a panel, a field) is never the view's. Left alone 3 s, it can drift round (`drift`: the title and the yard). Views (`VIEWS`, `set_view`, `next_view`): Free; Chase (behind the ship, its turns eased through); Cinematic (circling, nearer and further); Wide (70 units out); and two placed by a point: Fly-by (waits ahead by the ship's speed, a few seconds on, alternating sides, and cuts ahead once passed) and Shoulder (behind the ship, looking the way it points). Any drag, wheel or stick calls `take_over`: back to Free from where the view is (`_adopt`). The system screen's View row, C or the right stick's click; the pick kept in the settings (`view/camera`).
- **Flying** (`scripts/space/flight.gd`): a trip's time from its distance (45 units a second plus one, between 3 and 18 s), stopping short of the place by its size; a quadratic curve, bent sideways past the star when the straight line would come within twice its radius. Not flying, the ship circles the place it's at (`scripts/space/parking_orbit.gd`): a flat circle as far out as a trip stops, joined where the ship is, at 1.5 units a second, the ship turning smoothly to face along it.
- **The screens:** the title (`scripts/ui/title.gd`: as KTBT's, the latest five journeys ("games" in the code), All journeys two lines each with the whole sheet on hover, and two-click delete, `game_card.gd` saying a game in words), the yard (`scripts/yard/yard.gd`: every field in view at once, each named on its left: the name, the player's own words, the sheet's fields, four features with drawbacks (to become the one keynote, concept: Resonances); filled with the concept's example ship to start, Clear all to empty them), the system (`scripts/system/system_view.gd`: built from the game, the ship joining the circle round a place on its sunward side, the status panel, the maps in `system_map.gd` and `galaxy_map.gd` (each closed by its Back button, its key or Esc; zoomed, turned and moved by `map_view.gd`: the wheel or triggers zoom on the mouse, a right-drag or the right stick turns, a left-drag moves, a click that didn't drag picks; unzoomed and unturned each time it opens; the status panel and buttons hidden while one's open), a toast for what happened). The Esc menu (`scripts/ui/game_menu.gd`) changes with where it's opened, pauses in a system, and keeps the options in `scripts/settings.gd` (`user://settings.cfg`; tests switch to a file of their own with `use_file`. Never name a script's static function `reload`: every script already has one, which recompiles it and resets its static variables). Colours, panels and fonts in `scripts/ui/style.gd`: Exo 2 the project's default font (`fonts/`, SIL OFL), Orbitron for the gold headings of 22 px or more and buttons of 24 px or more. The window's icon is `icon.svg` (a star with three strings round it).

## The shape it's meant to have

From the concept; each line moves to "What's built" with its detail when it is.

- **Stages, one heavy job each:** the yard, the jump, flight, a situation, autopilot home. Each stage has the graphics card to itself.
- **Layers for a system,** each told about the ones before: star, sky, theme, planets, extras, situation, parts of the theme. The sky is a shader drawn from settings the AI chooses, so it costs no card time. Code rolls each layer's dice; the AI makes sense of them.
- **Facts in code:** damage, passengers, what's solved, which parts of the theme are back, the map. The AI chooses and narrates.
- **The fake AI** answers from fixtures in the tests, so everything runs on GitHub with no card.

## Where things are

| Where | What |
|---|---|
| `scenes/` | The title screen, the yard, the system (each a Node3D with its script) |
| `scripts/` | `game.gd` (the autoload), `settings.gd` |
| `scripts/galaxy/`, `scripts/space/`, `scripts/ship/` | The galaxy's dice; the sky, the view and flying; the generic ship |
| `scripts/system/`, `scripts/yard/`, `scripts/ui/` | The system scene and its maps; the yard; the title, the Esc menu, the look |
| `scripts/save/` | Saving games |
| `shaders/` | The starfield sky |
| `scripts/util/` | The run log, seeded randomness |
| `tests/unit/` | gdUnit4 tests, headless |
| `tools/` | The test runner, the plan check and commit gate, the Git LFS check, the quiet launcher |
| `docs/` | The devlog, served by GitHub Pages |
| `addons/gdUnit4/` | The test framework (MIT, in plain git) |

## Decisions made

- **Godot 4.7.2 and GDScript,** as WAISAD, so its pipeline, voice and dashboard come over as they are (23 Dec 2026).
- **One repo, everything committed to `main`,** planning in Markdown, not GitHub Issues (as WAISAD and KTBT).
