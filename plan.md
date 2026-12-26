# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md), in order: only what's still to do. Done work goes to the [devlog](docs/index.md); each part's detail and risks are in [plan-details.md](plan-details.md); the model's quirks in [llm-tuning.md](llm-tuning.md); setup in [toolchain.md](toolchain.md).

## Golden rules

Everything is checked against [golden-rules.md](golden-rules.md).

## Do next, in order

The whole loop is built and played (devlog, 25 Dec). Russell's way of working from here: make things first, tune later. The next things to make, in his order (25 Dec: each ship's hum, the livelier tunnel and the ship and crew talking done; the models kept off system memory done too, and speed left there: "it's smooth now", back to it only if Russell sees it stutter again; the ship's facing and engines done as well, 26 Dec: "basically works". Reordered 26 Dec: the ship's tunnel and its way of travelling first, so crafting a ship is all built, then that flow reviewed, then the crew helping with a trouble, then a first pass at found systems being better, then the 9B inventing troubles, all before the tuning); each stops at a quick version he plays once before the next starts. Whether a wait is too long is his to judge in play (no timed tests).

### 1. Now: each ship's own take on the tunnel

From the ship sheet's Wormhole effect: the 9B turns the player's words into choices from the tunnel's own settings and effects (code's list, never from nothing: rule 3), tinting and shaping each wormhole's own roll, never replacing it, which is all there is with no storyteller. How the wormhole opens and sounds, which is what that field asks for, is part of it. Asked once, when the ship's made. *Done when* two ships go through the same wormhole and it's plainly not the same trip.

### 2. Each ship's own way of travelling in a system

A new fact on the ship sheet, How it travels, in the captain's own words and kept as written (rule 4); from it the 9B chooses among code's own settings for how the ship looks and sounds as it flies between places (rule 3), asked once when the ship's made, as the tunnel's take is. With no words or no storyteller the ship flies as it does now. *Done when* Russell has flown two ships between places in one system and they plainly don't travel alike.

### 3. The ship-crafting flow reviewed

The yard made smooth, now the rest of crafting a ship is built (Russell, 26 Dec): the stages from words to launch gone through as one flow, and in it the facing and engines' buttons, which work but aren't easy to follow. One round of changes, then it stops (details in plan-details). *Done when* Russell has built a ship without asking what to do next.

### 4. The crew help with a system's trouble

On the Deal with it screen each head of department can offer one idea of their own for the trouble, worded by the 9B from the trouble's facts and who they are, and says a word on a try of the captain's; taking an idea is a try like any other, and code still rolls how it goes and keeps every fact (rule 3). Three ideas a trouble at most, one a head (rule 1); the screen opens without them and they come in as they're worded (rule 2). *Done when* Russell has put a trouble right on a crew member's idea, and another on his own with their word on it.

### 5. Found systems are better: a first pass

A system reached through a Resonance wormhole is worth the finding (Russell, 26 Dec). Two things, each code's to decide (rule 3). It's uncharted: its star and places come with no names, and the captain names them, kept as written (rule 4) and used in the log and on the channel; unnamed, a place shows as code labels it, so nothing waits on the naming (rule 2). And its resonance is a better pick: five offers where an ordinary system gives three (rule 1: five, no more), still one taken. *Done when* Russell has rung a wormhole open, named what he found there, and says the finding was worth the fixing.

### 6. The 9B invents troubles

Troubles and what's at fault at a place, made up by the 9B from code's dice (the system's facts and a rolled word or two) where code's fixed lists are used now; the lists stay for when there's no storyteller or its answer's late, and for the tests. Code still keeps every fact: what's solved, how a try went, what a cost hits (rule 3). It stops at troubles and faults: costs and extras are in Later. *Done when* Russell has played two systems whose troubles weren't on any list, and they could still be put right.

### 7. Tuning, later

- **One round on the asking,** with the 9B playing on five seeds, once the steps above are made: the try-out's faults (the judge leaning good, repeats judged good, the teller inventing costs, the mechanics showing), a trouble's title and goal, the teller ending on what's undone, and what play turned up in the resonances' offers and the log's entries (`llm-tuning.md` lists what each round left); then it stops.

- **The crew and the chatter, in that same round** (played and liked, 25 Dec; nothing changed till then; the crew's ideas for a trouble join it once they're built): whether the three crew keep to a written Crew line (rule 4: it often missed before the ask was reworded to treat the line as a quick description; the reworded ask is measured first, `run_tests.py --llm test_live_chatter` against `reports/chatter_live/live-2.md`, and if it still misses the captain's people get an ask of their own); names that are a manner or a joke; the crew saying "captain" where they mean the ship, or crediting a try to themselves; the ship's AI narrating. And in a play: whether twelve bursts a system and one every two minutes are the right amounts, and whether a new system's too quiet at first.

## For Russell to try

Nothing waiting.

## Bugs to fix

None known.

## Later

- **Costs and extras the 9B invents** (Russell, 25 Dec), after it invents troubles: a cost only once costs do something (nothing reads them yet), and still a thing code names; an invented extra needs a look of its own in space and on the map, which the sixteen kinds have. Still from code's dice, never from nothing.
- **The wormhole jump tried and changed in the yard:** a stage with variants to try on the spot, as the hum has (25 Dec).
- **How a journey ends** (Russell, 25 Dec: one system plays well now: to decide): turning for home, autopilot back through known systems, the log published.
- **The next system's theme heard near each wormhole,** to choose by ear (2 to 3 more themes made a system); the ship's own theme in each system's music; the log as a web page and read aloud; a ship that refuses or obeys grudgingly; refits. The whole loop's played now: any of these when picked (Russell, 25 Dec).
- **Crew who join and leave** (Russell, 25 Dec) as things happen on the journey: code decides when and who, the 9B only words them.
- **Resonances that grow or sour** (concept, 24 Dec): retold as the journey goes on, only ever as a line added beside the words they were earned with.
- **More for found systems,** after the first pass (Russell, 26 Dec): a found system as an echo of the one that opened it (its music a variation, its trouble a twist), a way into larger troubles that run across systems; and another ship met there, one of your own earlier journeys' with its crew on the channel.
- **Crossroads** (Russell, 25 Dec): some systems with four or five wormholes, as code's roll.
- **The other places in a system:** moons, comets, the belt and dwarf planets added, and the extras in 3D from their pictures, each looking like its words.
- **The ship's voice:** how it talks to you, when the voice comes in.

## Questions for Russell

None open: all answered 25 Dec, the answers in the [concept](concept.md#the-ship).
