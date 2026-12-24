# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md).
- **Only what's still to do goes here.** When something's built it comes out: what happened into the [devlog](docs/index.md), how it works into [architecture.md](architecture.md); a part-built item keeps only what's left.
- **The parts' own detail** (the ship, the systems, music, situations, the log, risks) is in [plan-details.md](plan-details.md): context for when a step or a playtest points at a part, not the order.
- Elsewhere: the model's quirks in [llm-tuning.md](llm-tuning.md), testing in [tests.md](tests.md), setup in [toolchain.md](toolchain.md), what exists now in the [README](README.md#where-it-got-to).

## Golden rules

[golden-rules.md](golden-rules.md): what everything here is checked against. In short: everything made has a budget; never make the player wait; code owns facts, dice and the map, the AI words, looks and music; what the player wrote about their ship is always true; no training until it's fun without it; test the riskiest part first, with a stopping point; playing never calls a paid or online AI; measure, don't guess; try the whole thing first; Claude pushes it further.

## Do next, in order

**The aim:** a game you can start, save and fly about in, made into the real game from there, never waiting: **each wormhole jump makes the next system within 60 seconds** (Russell, 24 Dec 2026), the time the wormhole and the ship reading its log take. Making things is measured against that budget, not tested at length on its own (the trap WAISAD fell into).

1. **Now: the jump, timed against 60 seconds.** (The basic game passed its first look on 24 Dec 2026: the [devlog](docs/index.md).) A script does one jump's making back to back on the live models: one system's layers (star, sky, planets, extras, situation, parts of the theme) on `qwen3.5:9b`, its pictures on FLUX.2 Klein, a theme on ACE-Step, the model switches between, each step timed; and, for the yard after it, a rough shape on TripoSR and a whole one on TRELLIS.2. The next system's theme counts against the time spent in the system before (it's made behind the wormholes ahead, as the concept has it), not the jump. *Passes if* the jump's own making fits in 60 s; if not, the slow step's asking is made smaller or fewer. **Stops after** one evening.
2. **Next: the ship built in the yard** (concept's "The yard"; Russell's choice, 24 Dec 2026, ahead of the riskier situations and music: it's where every journey starts, and it brings in the picture and shape tools the systems need anyway), on the models the jump timing brought over. First the whole flow end to end on the fake AI (blocks, placeholder pictures and shapes, the three looks, skipping at each stage), then the real models one at a time. *Passes if* a ship goes from words to whole model with the player never waiting on a blank (the time each stage takes, and the model switches between, measured the same evening as the jump). *Stops when* one ship has been built through every stage and launched; tuning how the ships look comes after the whole game plays.
3. **Then the actual game,** in the loop's order: the jump making a real system, situations, the music coming back, the log. Each gets its own plan, with its stopping point, when it's next. What to check in play as they come (from the proofs this replaced): systems that feel different from each other; themes told apart and their parts recognisable coming back (frequency bands against Demucs stems); whether a situation typed in is fun; a judge that says "good" to everything.

## Open questions

Not for now; each says what will answer it.

- **A longer mystery** (the themes as fragments of a larger piece that something is putting out of tune)? Parked (23 Dec 2026) until the linked systems have been played in text: whether one voyage is fun on its own decides whether a mystery is needed to carry it.
- **Does changing models between stages** (20 to 30 s to load, in WAISAD) fit inside a jump, an approach and the yard's stages? Measured in the jump timing (Now).
