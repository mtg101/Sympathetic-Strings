# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md).
- **Only what's still to do goes here.** When something's built it comes out: what happened into the [devlog](docs/index.md), how it works into [architecture.md](architecture.md); a part-built item keeps only what's left.
- **The parts' own detail** (the ship, the systems, music, situations, the log, risks) is in [plan-details.md](plan-details.md): context for when a step or a playtest points at a part, not the order.
- Elsewhere: the model's quirks in [llm-tuning.md](llm-tuning.md), testing in [tests.md](tests.md), setup in [toolchain.md](toolchain.md), what exists now in the [README](README.md#where-it-got-to).

## Golden rules

[golden-rules.md](golden-rules.md): what everything here is checked against. In short: everything made has a budget; never make the player wait; code owns facts, dice and the map, the AI words, looks and music; what the player wrote about their ship is always true; no training until it's fun without it; test the riskiest part first, with a stopping point; playing never calls a paid or online AI; measure, don't guess; try the whole thing first; Claude pushes it further.

## Do next, in order

**The aim:** a game you can start, save and fly about in, made into the real game from there, never waiting: **each wormhole jump makes the next system within 60 seconds** (Russell, 24 Dec 2026), the time the wormhole and the ship reading its log take. Making things is measured against that budget, not tested at length on its own (the trap WAISAD fell into).

1. **Now: the ship built in the yard** (concept's "The yard"; Russell's choice, 24 Dec 2026, ahead of the riskier situations and music: it's where every journey starts, and it brings in the picture and shape tools the systems need anyway). First the whole flow end to end on the fake makers (built: `scripts/ai/`, their times in `fake_time.gd` set from the jump timing's: Klein 1.3 s a picture loaded, TripoSR under 2 s a rough shape, TRELLIS.2 45 s whole, in `llm-tuning.md`, the three kept models kept together; the blocks, pictures and shape stages) (started 24 Dec 2026 in a second session; each job committed when its tests pass, Russell). (The jump timing, run alongside, passed: 37.6 s at the dice's most with the 9B, Klein and TripoSR kept loaded, so they're loaded once before the first jump and kept.)
   The whole flow on the fakes is built (24 Dec 2026: blocks, pictures, shape, launching at any stage, everything kept beside the save; the devlog). Left, in order:
   1. **Russell's first look** (F5, New journey: his choice, 24 Dec): the strip under the ship, Build my ship, the sliders, the pictures, Next: shape and its looks, launching. *For:* what's wrong on screen before the real models go in (nothing's been seen drawn: GitHub's pictures have no text).
   2. **The real models one at a time,** behind the makers' same calls: the 9B reading the blocks (WAISAD's Ollama backend), then Klein painting (ComfyUI), then TripoSR's rough shape, then TRELLIS.2's whole one, each tried in the yard before the next. *For:* the waits measured in the game, against the jump timing's.

   On what the jump timing used (the 9B, Klein and TripoSR loaded once in the yard and kept). *Passes if* a ship goes from words to whole model with the player never waiting on a blank (each stage's time measured in the game, against the timing's). *Stops when* one ship has been built through every stage and launched, first on the fakes (reached, 24 Dec), then on the real models; tuning how the ships look comes after the whole game plays.
2. **Now, alongside the yard: Russell's turn with the two try-outs** (run overnight 24 to 25 Dec 2026; what they found is in `llm-tuning.md` and plan-details' "Music and sound", "Risks" and "Situations"):
   1. **Listen to the themes** in `reports/theme_try/night-1/` (`report.md` says what to play): are the five different enough to choose a wormhole by ear, and does a part, by filters or by stems (`parts/`), sound like its theme coming back? *For:* which split the puzzle uses (stems lead by the numbers: filters leave the high part nearly silent).
   2. **Play the situation:** `python tools/situation_try.py`, and type what you try. Is it fun? Does the judge feel fair? *For:* whether typing is the game; the asking is fixed after this (the judge leaning "good", the teller breaking rule 4 and showing the dice), not before.
   *Passes when* each has an answer that sets what's next: stems or filters chosen for the puzzle (or neither, if no part sounds like its theme: then the puzzle's rethought); and if typing what you try isn't fun, situations are rethought before any asking is tuned. *Stops when* Russell has listened and played once; what he finds goes into plan-details for when the music and situations come into the game.
3. **Then the actual game,** in the loop's order: the jump making a real system, situations, the music coming back, the log. Each gets its own plan, with its stopping point, when it's next. What to check in play as they come (from the proofs this replaced): systems that feel different from each other; themes told apart and their parts recognisable coming back, and the situations played, each checked again in the game after Russell's first listen and play (his turn with the try-outs, above).

## Open questions

Not for now; each says what will answer it.

- **A longer mystery** (the themes as fragments of a larger piece that something is putting out of tune)? Parked (23 Dec 2026) until the linked systems have been played in text: whether one voyage is fun on its own decides whether a mystery is needed to carry it.
- **Do the theme and the whole models fit round the kept models?** The jump fits only with the 9B, Klein and TripoSR kept loaded (24 Dec 2026, `llm-tuning.md`); ACE-Step (20 s a theme loaded), Demucs (about 1 s a theme) and TRELLIS.2 (45 s a whole ship) take turns on the card in the system, and the game's own drawing shares it too. Measured when the jump is built in the game.
