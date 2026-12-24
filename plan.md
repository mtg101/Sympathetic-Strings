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
2. **Now, alongside the jump timing: the ship built in the yard** (concept's "The yard"; Russell's choice, 24 Dec 2026, ahead of the riskier situations and music: it's where every journey starts, and it brings in the picture and shape tools the systems need anyway). First the whole flow end to end on the fake makers (built: `scripts/ai/`, their times in `fake_time.gd` to be set from the jump timing), which needs nothing from the jump timing (started 24 Dec 2026 in a second session; each job committed when its tests pass, Russell). The two Now steps run in parallel sessions; this one's next job is the first below:
   1. **Blocks:** code's kit replaces the generic ship (its default blocks are what skipping at once launches); the words fake reads the player's words into three layouts; pick one, tweak length, span, engines, bulk and two colours. *For:* the ship the player sees at once, and what the pictures are painted from.
   2. **Pictures:** four placeholders arriving one at a time while the player fills in the sheet; pick one, or ask in words for a change to it (only that one painted again; one waiting repaint per picture). *For:* the look the shape is made from, with the player busy while it's painted.
   3. **Shape:** rough, then whole behind it; the three looks drawn by code; launching early flies the rough shape until the whole one takes its place. *For:* the ship that flies, and the waits the plan worries about (between picking a picture and its rough shape).
   4. **Skip at every stage, and saving** what was chosen and made beside the save; tests for each. *For:* a journey that reloads its ship without making anything again, and tests that launch in a moment.

   Then the real models one at a time, on what the jump timing brought over. *Passes if* a ship goes from words to whole model with the player never waiting on a blank (the time each stage takes, and the model switches between, measured the same evening as the jump). *Stops when* one ship has been built through every stage and launched, first on the fakes, then on the real models; tuning how the ships look comes after the whole game plays.
3. **Then the actual game,** in the loop's order: the jump making a real system, situations, the music coming back, the log. Each gets its own plan, with its stopping point, when it's next. What to check in play as they come (from the proofs this replaced): systems that feel different from each other; themes told apart and their parts recognisable coming back (frequency bands against Demucs stems); whether a situation typed in is fun; a judge that says "good" to everything.

## Open questions

Not for now; each says what will answer it.

- **A longer mystery** (the themes as fragments of a larger piece that something is putting out of tune)? Parked (23 Dec 2026) until the linked systems have been played in text: whether one voyage is fun on its own decides whether a mystery is needed to carry it.
- **Does changing models between stages** (20 to 30 s to load, in WAISAD) fit inside a jump, an approach and the yard's stages? Measured in the jump timing (Now).
