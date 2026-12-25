# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md), in order: only what's still to do. Done work goes to the [devlog](docs/index.md); each part's detail and risks are in [plan-details.md](plan-details.md); the model's quirks in [llm-tuning.md](llm-tuning.md); setup in [toolchain.md](toolchain.md).

## Golden rules

Everything is checked against [golden-rules.md](golden-rules.md).

## Do next, in order

The whole loop is built and played (devlog, 25 Dec). Russell's way of working from here: make things first, tune later. The next things to make, in his order (25 Dec: each ship's hum, the livelier tunnel and the ship and crew talking done; the models kept off system memory next); each stops at a quick version he plays once before the next starts. Whether a wait is too long is his to judge in play (no timed tests).

### 1. Now: the models kept off system memory

When the 12 GB card fills, a model spills into system memory and crawls (Russell, 25 Dec; seen twice: a theme that never finished before the music server's offload switch, and a hum that took 206 s against 7 with the 9B still on the card). Where Russell's noticed it (25 Dec): most in the wormhole tunnel, and when newly in a system; the yard's generally fine but still to check. So everywhere's checked, and the chatter's a new thing to watch: it brings the 9B onto the card whenever it's free. Measure first: what's on the card, and what's spilled, as each maker takes its turn through a real play: the yard (the hums add the music model there, beside the painter and the shaper), the tunnel, arriving, and a system being made. Then make each hand-over leave room before the next model loads. *Done when* a play from the yard through a jump shows no maker's job run with the card full. It stops at one round of measuring and fixing.

### 2. Each ship's own take on the tunnel

From the ship sheet's Wormhole effect: the 9B turns the player's words into choices from the tunnel's own settings and effects (code's list, never from nothing: rule 3), tinting and shaping each wormhole's own roll, never replacing it, which is all there is with no storyteller. How the wormhole opens and sounds, which is what that field asks for, is part of it. Asked once, when the ship's made. *Done when* two ships go through the same wormhole and it's plainly not the same trip.

### 3. The 9B invents troubles

Troubles and what's at fault at a place, made up by the 9B from code's dice (the system's facts and a rolled word or two) where code's fixed lists are used now; the lists stay for when there's no storyteller or its answer's late, and for the tests. Code still keeps every fact: what's solved, how a try went, what a cost hits (rule 3). It stops at troubles and faults: costs and extras are in Later. *Done when* Russell has played two systems whose troubles weren't on any list, and they could still be put right.

### 4. Tuning, later

- **One round on the asking,** with the 9B playing on five seeds, once the steps above are made: the try-out's faults (the judge leaning good, repeats judged good, the teller inventing costs, the mechanics showing), a trouble's title and goal, the teller ending on what's undone, and what play turned up in the resonances' offers and the log's entries (`llm-tuning.md` lists what each round left); then it stops.

- **The crew and the chatter, in that same round** (played and liked, 25 Dec; nothing changed till then): whether the three crew keep to a written Crew line (rule 4: it often missed before the ask was reworded to treat the line as a quick description; the reworded ask is measured first, `run_tests.py --llm test_live_chatter` against `reports/chatter_live/live-2.md`, and if it still misses the captain's people get an ask of their own); names that are a manner or a joke; the crew saying "captain" where they mean the ship, or crediting a try to themselves; the ship's AI narrating. And in a play: whether twelve bursts a system and one every two minutes are the right amounts, and whether a new system's too quiet at first.

## For Russell to try

Nothing waiting (25 Dec): the hum's loop and the ship's channel are played and kept.

## Bugs to fix

- **A ring ship faces the wrong way in flight** (Russell, 25 Dec, seen on Halo Wanderer): it flies edge first, rolling like a wheel, its hub's engines out to one side. Not now: fixed when the ships are next worked on (details in plan-details).

## Later

- **Costs and extras the 9B invents** (Russell, 25 Dec), after it invents troubles: a cost only once costs do something (nothing reads them yet), and still a thing code names; an invented extra needs a look of its own in space and on the map, which the sixteen kinds have. Still from code's dice, never from nothing.
- **Each ship's own way of travelling in a system** (Russell, 25 Dec): its own effect as it flies between places, made from a new fact on the ship sheet (how it travels), as the hum and the tunnel are from theirs.
- **The wormhole jump tried and changed in the yard:** a stage with variants to try on the spot, as the hum has (25 Dec).
- **How a journey ends** (Russell, 25 Dec: one system plays well now: to decide): turning for home, autopilot back through known systems, the log published.
- **The next system's theme heard near each wormhole,** to choose by ear (2 to 3 more themes made a system); the ship's own theme in each system's music; the log as a web page and read aloud; a ship that refuses or obeys grudgingly; refits. The whole loop's played now: any of these when picked (Russell, 25 Dec).
- **The crew help with a system's trouble** (Russell, 25 Dec): they comment on it and can help put it right: on the Deal with it screen, a head of department's own idea or a word on yours, from the trouble's facts. Code still rolls how a try goes.
- **Crew who join and leave** (Russell, 25 Dec) as things happen on the journey: code decides when and who, the 9B only words them.
- **Resonances that grow or sour** (concept, 24 Dec): retold as the journey goes on, only ever as a line added beside the words they were earned with.
- **A found wormhole better than an ordinary one** (Russell, 25 Dec), somehow: to be decided.
- **Crossroads** (Russell, 25 Dec): some systems with four or five wormholes, as code's roll.
- **The other places in a system:** moons, comets, the belt and dwarf planets added, and the extras in 3D from their pictures, each looking like its words.
- **The ship's voice:** how it talks to you, when the voice comes in.

## Questions for Russell

None open: all answered 25 Dec, the answers in the [concept](concept.md#the-ship).
