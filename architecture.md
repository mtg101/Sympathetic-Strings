# Sympathetic Strings: Architecture

How what's built works. What the game is meant to be is in [concept.md](concept.md); what's still to build in [plan.md](plan.md).

Nothing of the game is built yet: the first proofs are text and music try-outs. What exists is what every later part stands on, brought over from WAISAD.

## What's built

- **The run log** (`scripts/util/run_log.gd`): one JSON object per line, one file per run, in `logs/` from the editor and the tests, in the user folder in an exported game. Everything the AI is asked and answers goes in it, so a log alone shows what happened. Watchers get each line on the main thread.
- **Seeded randomness** (`scripts/util/seeded_rng.gd`): every random choice comes from a generator made from the voyage's seed and a name saying what it's for ("system:3/planets"), so the same seed always gives the same galaxy, and a new use of randomness doesn't shift the others. The hashing is FNV-1a, the same on every platform and Godot version. This is where code's dice (golden rule 3) start.

## The shape it's meant to have

From the concept; each line moves to "What's built" with its detail when it is.

- **Stages, one heavy job each:** the yard, the jump, flight, a situation, autopilot home. Each stage has the graphics card to itself.
- **Layers for a system,** each told about the ones before: star, sky, theme, planets, extras, situation, parts of the theme. The sky is a shader drawn from settings the AI chooses, so it costs no card time. Code rolls each layer's dice; the AI makes sense of them.
- **The view and the maps:** a third-person camera round the ship; a system map and a galaxy map drawn from what code knows, used to choose where the ship goes.
- **Games and saves:** one JSON file per game (a galaxy, its seed and its ship) in `user://saves/`, written after each jump, situation and refit; what was made kept beside it. An Esc menu with options, from WAISAD's.
- **Facts in code:** damage, passengers, what's solved, which parts of the theme are back, the map. The AI chooses and narrates.
- **The fake AI** answers from fixtures in the tests, so everything runs on GitHub with no card.

## Where things are

| Where | What |
|---|---|
| `scripts/util/` | The run log, seeded randomness |
| `tests/unit/` | gdUnit4 tests, headless |
| `tools/` | The test runner, the plan check and commit gate, the Git LFS check, the quiet launcher |
| `docs/` | The devlog, served by GitHub Pages |
| `addons/gdUnit4/` | The test framework (MIT, in plain git) |

## Decisions made

- **Godot 4.7.2 and GDScript,** as WAISAD, so its pipeline, voice and dashboard come over as they are (23 Dec 2026).
- **One repo, everything committed to `main`,** planning in Markdown, not GitHub Issues (as WAISAD and KTBT).
