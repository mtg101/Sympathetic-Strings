# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md), in order: only what's still to do. Done work goes to the [devlog](docs/index.md); each part's detail and risks are in [plan-details.md](plan-details.md); the model's quirks in [llm-tuning.md](llm-tuning.md); setup in [toolchain.md](toolchain.md).

## Golden rules

Everything is checked against [golden-rules.md](golden-rules.md).

## Do next, in order

The whole loop is built and played (devlog, 25 Dec). Russell's way of working from here: make things first, tune later. The next things to make, in his order (25 Dec: each ship's hum, the livelier tunnel and the ship and crew talking done; the models kept off system memory done too, and speed left there: "it's smooth now", back to it only if Russell sees it stutter again; the ship's facing and engines done as well, 26 Dec: "basically works". the ship's take on the tunnel done, 26 Dec, chosen in the yard's Wormhole stage. Reordered 26 Dec: the yard's stages re-cut, with the ship's way of travelling, and the crew's portraits, first, so crafting a ship is all built (it is, and tried, 26 Dec), then that flow reviewed, then the crew helping with a trouble, then a first pass at found systems being better, then the 9B inventing troubles, all before the tuning); each stops at a quick version he plays once before the next starts (Engines and Movement, Look as sliders, the crew's portraits and the way of travelling all tried by Russell, 26 Dec: "happy with it for now"). Whether a wait is too long is his to judge in play (no timed tests).

### 1. Now: the ship-crafting flow reviewed

The yard made one flow from words to launch (Russell, 26 Dec, on his first look at the eight stages: Pictures, Shape, Look, Engines, Hum, Movement, Wormhole, Crew). One round of these jobs, in order, then it stops (details and risks in plan-details). *Done when* Russell has built a ship without asking what to do next; if he can't, what stopped him is the next round's list, agreed before it starts.

- **A random ship to start from.** A new game opens on a ship already written from code's dice, the player's to change (rule 4: theirs from then on), with one button, Another ship, for a different one; the six ready-written ships and Clear all go. For: no blank page, and no list to choose from.
- **Words first, then crafting, on two screens.** The words fill the screen only while they're being written; then they fold into a ship's page like the one in the game (the words can be gone back to and changed at any time: only what was made from the changed words is made again), which fills in as each stage is done (its picture, look, engines, hum, way of travelling, wormholes, crew and their faces), beside the ship itself wearing each choice. For: seeing what's been made so far, and room for the stages.
- **Every stage done, in order, before launch.** Next is greyed out till the stage has its choice, the stages show which are done, and Launch comes after the last, once the shape's finished too; in Hum, Movement and Wormhole the first take is picked for you; "Finish it for me and launch" goes, and so does everything made after launch for a ship that left early (no older journeys are kept: Russell, 26 Dec). Shape is done when the shape's finished, a minute or so, the stage saying how long is left (Russell, 26 Dec: the proper shape's needed before it can be customised, and rule 2 is about the game once it starts). For: a ship that's whole when it flies.
- **Larger previews for the wormhole and the way of travelling.** The take pointed at or picked shown large where the ship is (the wormhole filling that space, the way of travelling on the player's own ship), the five staying as small buttons with their lines. For: telling five takes apart.
- **The facing and engines' buttons,** which work but aren't easy to follow, gone through once the rest is laid out.

### 2. The crew help with a system's trouble

On the Deal with it screen each head of department, shown by their portrait, can offer one idea of their own for the trouble, worded by the 9B from the trouble's facts and who they are, and says a word on a try of the captain's; taking an idea is a try like any other, and code still rolls how it goes and keeps every fact (rule 3). Three ideas a trouble at most, one a head (rule 1); the screen opens without them and they come in as they're worded (rule 2). *Done when* Russell has put a trouble right on a crew member's idea, and another on his own with their word on it.

### 3. Found systems are better: a first pass

A system reached through a Resonance wormhole is worth the finding (Russell, 26 Dec). Two things, each code's to decide (rule 3). It's uncharted: its star and places come with no names, and the captain names them, kept as written (rule 4) and used in the log and on the channel; unnamed, a place shows as code labels it, so nothing waits on the naming (rule 2). And its resonance is a better pick: five offers where an ordinary system gives three (rule 1: five, no more), still one taken. *Done when* Russell has rung a wormhole open, named what he found there, and says the finding was worth the fixing.

### 4. The 9B invents troubles

Troubles and what's at fault at a place, made up by the 9B from code's dice (the system's facts and a rolled word or two) where code's fixed lists are used now; the lists stay for when there's no storyteller or its answer's late, and for the tests. Code still keeps every fact: what's solved, how a try went, what a cost hits (rule 3). It stops at troubles and faults: costs and extras are in Later. *Done when* Russell has played two systems whose troubles weren't on any list, and they could still be put right.

### 5. Tuning, later

- **One round on the asking,** with the 9B playing on five seeds, once the steps above are made: the try-out's faults (the judge leaning good, repeats judged good, the teller inventing costs, the mechanics showing), a trouble's title and goal, the teller ending on what's undone, and what play turned up in the resonances' offers and the log's entries, and the tunnel's take filling gaps with guesses (a pace, fine streaks and a rising hum chosen where the words say nothing; a guessed colour then kept in all five of the yard's takes), the way of travelling's the same (a hushed hum on most ships, a line of light and white where the words name no trail or colour), the bob sliders' Sway given to ships that aren't alive, and the Look's first choice (wear overdone on some ships, bare metal missed, lights guessed), the engines' (amber where the words say nothing, None and three of the styles never chosen) and the bob's Lean at 8 on most ships (`llm-tuning.md` lists what each round left); then it stops.

- **The crew and the chatter, in that same round** (played and liked, 25 Dec; nothing changed till then; the crew's ideas for a trouble join it once they're built): whether the three crew keep to a written Crew line (rule 4: it often missed before the ask was reworded to treat the line as a quick description; the reworded ask is measured first, `run_tests.py --llm test_live_chatter` against `reports/chatter_live/live-2.md`, and if it still misses the captain's people get an ask of their own); names that are a manner or a joke; the crew saying "captain" where they mean the ship, or crediting a try to themselves; the ship's AI narrating. The crew's portraits too (`llm-tuning.md`, 26 Dec: one round done, the first frame kept): crews that all look one age and kind whatever the Crew line says, a line's detail painted literally (a green-lit face), a crew that isn't people (a swarm) painted as a person (the ship painted into the portrait is gone, 26 Dec, with its description out of the painter's ask). And in a play: whether twelve bursts a system and one every two minutes are the right amounts, and whether a new system's too quiet at first.

## For Russell to try

Nothing waiting: Look as sliders with the lights, Engines and Movement, the crew's portraits and each ship's way of travelling all tried, 26 Dec ("happy with it for now").

## Bugs to fix

None known.

## Later

- **Costs and extras the 9B invents** (Russell, 25 Dec), after it invents troubles: a cost only once costs do something (nothing reads them yet), and still a thing code names; an invented extra needs a look of its own in space and on the map, which the sixteen kinds have. Still from code's dice, never from nothing.
- **How a journey ends** (Russell, 25 Dec: one system plays well now: to decide): turning for home, autopilot back through known systems, the log published.
- **The next system's theme heard near each wormhole,** to choose by ear (2 to 3 more themes made a system); the ship's own theme in each system's music; the log as a web page and read aloud; a ship that refuses or obeys grudgingly; refits. The whole loop's played now: any of these when picked (Russell, 25 Dec).
- **Crew who join and leave** (Russell, 25 Dec) as things happen on the journey: code decides when and who, the 9B only words them.
- **Resonances that grow or sour** (concept, 24 Dec): retold as the journey goes on, only ever as a line added beside the words they were earned with.
- **More for found systems,** after the first pass (Russell, 26 Dec): a found system as an echo of the one that opened it (its music a variation, its trouble a twist), a way into larger troubles that run across systems; and another ship met there, one of your own earlier journeys' with its crew on the channel.
- **Crossroads** (Russell, 25 Dec): some systems with four or five wormholes, as code's roll.
- **The other places in a system:** moons, comets, the belt and dwarf planets added, and the extras in 3D from their pictures, each looking like its words.
- **The ship's voice:** how it talks to you, when the voice comes in.

## Questions for Russell

None open: the crafting review's answered 26 Dec, the answers in the [concept](concept.md#the-ship).
