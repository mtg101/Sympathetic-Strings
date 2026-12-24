# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md).
- **Only what's still to do goes here.** When something's built it comes out: what happened into the [devlog](docs/index.md), how it works into [architecture.md](architecture.md); a part-built item keeps only what's left.
- **The parts' own detail** (the ship, the systems, music, situations, the log, risks) is in [plan-details.md](plan-details.md): context for when a proof points at a part, not the order.
- Elsewhere: the model's quirks in [llm-tuning.md](llm-tuning.md), testing in [tests.md](tests.md), setup in [toolchain.md](toolchain.md), what exists now in the [README](README.md#where-it-got-to).

## Golden rules

[golden-rules.md](golden-rules.md): what everything here is checked against. In short: everything made has a budget; never make the player wait; code owns facts, dice and the map, the AI words, looks and music; what the player wrote about their ship is always true; no training until it's fun without it; test the riskiest part first, with a stopping point; playing never calls a paid or online AI; measure, don't guess; try the whole thing first; Claude pushes it further.

## Do next, in order

**The aim:** find out cheaply whether a voyage is worth taking, in text and by ear, before anything is drawn.

1. **Now: twenty systems, in text.** The 9B writes 20, all layers (star, sky, theme, planets, extras, situation, parts of the theme), from code's dice, and they're read in one go. *Passes if they feel different from each other and a few make you want to visit.* **Stops after** one evening, as the concept says; if they all read alike, at most one more evening changing the asking (more or different dice, smaller questions) before rethinking.
2. **Ten themes by ear.** Made from ten of the twenty systems, then matched back to them blind; some split into parts and brought back; each looped. *Passes if 7 of 10 or more are matched, the return of a part feels good, and the loops have no audible seam (or one code can hide with a crossfade).* Also times how long a theme takes to make, for the jump's budget. **Stops after** two evenings, setup included.
3. **Three linked systems, played in text.** One ready-written ship, a situation in each, a log entry per jump. *Passes if you want a fourth.* **Stops after** two evenings; if it's dull after that, rethink before drawing anything.
4. **The first thing to look at:** the yard, one jump, one system, in Godot, seen from behind the ship, with the system map to get about, saved as it goes. Then stars, planets, stations and events, in that order. Each gets its own plan, with its stopping point, when it's next.

## Open questions

Not for now; each says what will answer it.

- **A longer mystery** (the themes as fragments of a larger piece that something is putting out of tune)? Parked (23 Dec 2026) until the linked systems have been played in text: whether one voyage is fun on its own decides whether a mystery is needed to carry it.
- **Can the ship's own theme be heard inside each system's music?** After the themes proof shows what ACE-Step can be asked for.
- **Does changing models between stages** (20 to 30 s to load, in WAISAD) fit inside a jump and an approach? Measured when the first jump is built.
- **When a friend's ship visits,** how is its text kept safe to show and to feed to the AI? Only when the page carries the ship.
