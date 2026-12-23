# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md).
- **Only what's still to do goes here.** When something's built it comes out: what happened into the [devlog](docs/index.md), how it works into [architecture.md](architecture.md); a part-built item keeps only what's left.
- **The parts' own detail** (the ship, the systems, music, situations, the log, risks) is in [plan-details.md](plan-details.md): context for when a proof points at a part, not the order.
- Elsewhere: the model's quirks in [llm-tuning.md](llm-tuning.md), testing in [tests.md](tests.md), setup in [toolchain.md](toolchain.md), what exists now in the [README](README.md#where-it-got-to).

## Golden rules

[golden-rules.md](golden-rules.md): what everything here is checked against. In short: everything made has a budget; never make the player wait; code owns facts, dice and the map, the AI words, looks and music; what the player wrote about their ship is always true; no training until it's fun without it; test the riskiest part first, with a stopping point; playing never calls a paid or online AI; measure, don't guess; try the whole thing first; Claude pushes it further.

## Do next, in order

**The aim:** find out cheaply whether a voyage is worth taking, in text and by ear, before anything is drawn.

1. **Now: refining the concept.** The questions below, each with a recommendation; answers go into [concept.md](concept.md) (the decision) and come out of here. **Done when** each is answered or parked, in one sitting.
2. **Twenty systems, in text.** The 9B writes 20, all layers (star, theme, planets, extras, situation, parts of the theme), from code's dice, and they're read in one go. *Passes if they feel different from each other and a few make you want to visit.* **Stops after** one evening, as the concept says; if they all read alike, at most one more evening changing the asking (more or different dice, smaller questions) before rethinking.
3. **Three linked systems, played in text.** One ready-written ship, a situation in each, a log entry per jump. *Passes if you want a fourth.* **Stops after** two evenings; if it's dull after that, rethink before drawing anything.
4. **Ten themes by ear.** Made from ten of the twenty systems, then matched back to them blind; some split into parts and brought back; each looped. *Passes if 7 of 10 or more are matched, the return of a part feels good, and the loops have no audible seam (or one code can hide with a crossfade).* Also times how long a theme takes to make, for the jump's budget. **Stops after** two evenings, setup included.
5. **The first thing to look at:** the yard, one jump, one system, in Godot. Then stars, planets, stations and events, in that order. Each gets its own plan, with its stopping point, when it's next.

## Questions for Russell

Each with a recommendation and a one-line reason. Answered, the decision goes into the concept.

- **The order of the proofs.** The concept has the linked systems in text before the themes by ear. *Recommended: themes by ear second, straight after the twenty systems.* The music is the least known part (not measured, ACE-Step not tried) and the whole loop hangs on parts of a theme coming back (rule 6); it only needs the twenty systems, not the linked ones. Against it: the linked systems are the only end-to-end try among the proofs (rule 9), so they'd find out sooner whether a voyage is fun at all.
- **How a theme is split into parts.** Low, middle and high could be frequency bands (filters in code: always works, but a band isn't a part a musician would recognise), separated stems (Demucs: bass, drums, the rest; nicer, but may smear, and one more model to run on the player's PC during the jump), or asked for separately (the model making each part: least likely to fit together). *Recommended: try bands and stems side by side in the themes proof.* It's the puzzle's foundation, and both are cheap to try on the same ten themes.
- **Who decides how a situation turns out.** The concept has the AI pick from works / works at a cost / goes wrong. *Recommended: the AI judges how well the attempt fits the ship and the facts (good, fair, poor), code rolls the outcome with odds set by that judgement, then the AI tells what happened.* Dice are code's (rule 3), it keeps some surprise even for a good idea, and a small model asked to pick its own outcome tends to always pick success.
- **How much flying the player does.** *Recommended: choose where to go within a system and the ship flies itself, the time taken set by code; steering by hand only when finding the wormhole by ear.* Code owning travel time is what lets distance hide the making (rule 2), and steering by ear is the one moment where hand control is the game.
- **What the ship does when it disagrees.** *Recommended: it says so in its own voice, does it anyway, and remembers it in the log.* The player stays in charge, and the log's "own opinion of your decisions" already gives the disagreement somewhere to go.
- **A longer mystery** (the themes as fragments of a larger piece being put out of tune). *Recommended: park it until the linked systems have been played in text.* Whether one voyage is fun on its own decides whether a mystery is needed to carry it.

## Open questions

Not for now; each says what will answer it.

- **Can the ship's own theme be heard inside each system's music?** After the themes proof shows what ACE-Step can be asked for.
- **Does changing models between stages** (20 to 30 s to load, in WAISAD) fit inside a jump and an approach? Measured when the first jump is built.
- **When a friend's ship visits,** how is its text kept safe to show and to feed to the AI? Only when the page carries the ship.
