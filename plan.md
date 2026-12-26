# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md), in order: only what's still to do. Done work goes to the [devlog](docs/index.md); each part's detail and risks are in [plan-details.md](plan-details.md); the model's quirks in [llm-tuning.md](llm-tuning.md); setup in [toolchain.md](toolchain.md).

## Golden rules

Everything is checked against [golden-rules.md](golden-rules.md).

## Do next, in order

The whole loop is built and played (devlog, 25 Dec). Russell's way of working from here: make things first, tune later. The next things to make, in his order (25 Dec: each ship's hum, the livelier tunnel and the ship and crew talking done; the models kept off system memory done too, and speed left there: "it's smooth now", back to it only if Russell sees it stutter again; the ship's facing and engines done as well, 26 Dec: "basically works". the ship's take on the tunnel done, 26 Dec, chosen in the yard's Wormhole stage. Reordered 26 Dec: the yard's stages re-cut, with the ship's way of travelling, and the crew's portraits, first, so crafting a ship is all built (it is, and tried, 26 Dec), then that flow reviewed, then the crew helping with a trouble, then a first pass at found systems being better, then the 9B inventing troubles, all before the tuning); each stops at a quick version he plays once before the next starts (Engines and Movement, Look as sliders, the crew's portraits and the way of travelling all tried by Russell, 26 Dec: "happy with it for now"). Whether a wait is too long is his to judge in play (no timed tests).

### 1. Now: the ship-crafting flow reviewed

The yard made one flow from words to launch (Russell, 26 Dec, on his first look at the eight stages: Pictures, Shape, Look, Engines, Hum, Movement, Wormhole, Crew). One round of these jobs, in order, then it stops (the first, a random ship to start from, is built and tried; the second, the words first and then crafting on two screens, is built and waiting below) (details and risks in plan-details). *Done when* Russell has built a ship without asking what to do next; if he can't, what stopped him is the next round's list, agreed before it starts.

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

One round, once the steps above are made: each ask changed once at most, measured before and after on the same seeds (a trouble with the 9B playing five seeds), then it stops. The numbers each earlier round left are in `llm-tuning.md`. A line marked *if play shows it* is left alone unless Russell's seen it.

- **Dealing with a trouble** (changed in play, never measured): the judge leaning good, and judging a repeat good; the teller inventing costs or making them last for ever; the mechanics showing ("the dice say"); the teller echoing the try, or ending on what's undone; a trouble's title and goal.
- **The crew and the channel:** first, whether the three keep to a written Crew line (rule 4): the reworded ask measured (`run_tests.py --llm test_live_chatter` against `reports/chatter_live/live-2.md`); if it still misses, the captain's people get an ask of their own. Then names that are a manner or a joke; "captain" said where the ship's meant; a try credited to themselves; the ship's AI narrating. The crew's ideas for a trouble join once they're built.
- **How much chatter,** judged in a play: twelve bursts a system and one every two minutes; a new system too quiet at first.
- **The crew's portraits:** a crew all one age and kind whatever the Crew line says; a line's detail painted literally (a green-lit face); a crew that isn't people (a swarm) painted as a person.
- **The storyteller's first choices in the yard:** Look (wear overdone, bare metal missed, lights guessed); Engines (amber where the words say nothing; None, twin, triple and sparks never chosen); the bob (Sway on ships that aren't alive, Lean at 8 on most).
- **The takes, wormhole and way of travelling:** gaps filled with guesses, then kept in all five (a pace, fine streaks and a rising hum in the tunnel; a hushed hum, white and a line of light on a trip); "tears open" for words about no opening; sound marked as spoken of where it isn't; a line that says more than its take has, or only lists its settings; grey with no colour of its own.
- **The random ship:** nine travel phrases in ten begin "It leaves a trail of", and name things no list has.
- **Resonances' offers and the log's entries,** *if play shows it*: an offer that's the system's music or a place, not a thing aboard, says no use, or costs more than a nuisance; an entry leaning on one phrase of the personality, or muddling who did what.
- **A system's words, maps, pictures and theme,** *if play shows it* (plan-details, The systems; Music and sound).
- **Set by eye, no model asked,** with Russell watching: the sizes written before anyone saw them (the engines' styles, the Look sliders' ranges, the way of travelling's effects and its hum on a trip: plan-details, The ship).

## For Russell to try

**Words first, then crafting** (built 26 Dec). Passes when, at any stage, the page shows you what's been made and what's left.

- Start a new game: only the words and the ship are on screen, with Craft my ship where Launch was.
- Press Craft my ship: the words fold into a narrower page on the left, and the stages appear.
- Go through a few stages: each one's line on the page ticks and says what was made (the crew's faces on the Crew line).
- Press ‹ Its words, change the Hum line, craft again: you're back on the stage you left.
- Change the description, craft again: the pictures are painted afresh.
- Look at: where the ship sits, whether the page's lines are big enough to read, and how each stage uses the wider strip.

## Bugs to fix

None known.

## Later

- **Costs and extras the 9B invents** (Russell, 25 Dec), after it invents troubles: a cost only once costs do something (nothing reads them yet), and still a thing code names; an invented extra needs a look of its own in space and on the map, which the sixteen kinds have. Still from code's dice, never from nothing.
- **The captain's log as a web page to share** (Russell, 26 Dec: "we do need" it): a journey's log written out as one page a player can send to someone, made by code from the entries already kept (nothing new asked of a model, nothing online while the game's played: rule 7).
- **How a journey ends** (Russell, 25 Dec: one system plays well now: to decide): turning for home, autopilot back through known systems, the log published.
- **The next system's theme heard near each wormhole,** to choose by ear (2 to 3 more themes made a system); the ship's own theme in each system's music; the log read aloud; a ship that refuses or obeys grudgingly; refits. The whole loop's played now: any of these when picked (Russell, 25 Dec).
- **Crew who join and leave** (Russell, 25 Dec) as things happen on the journey: code decides when and who, the 9B only words them.
- **Resonances that grow or sour** (concept, 24 Dec): retold as the journey goes on, only ever as a line added beside the words they were earned with.
- **More for found systems,** after the first pass (Russell, 26 Dec): a found system as an echo of the one that opened it (its music a variation, its trouble a twist), a way into larger troubles that run across systems; and another ship met there, one of your own earlier journeys' with its crew on the channel.
- **Crossroads** (Russell, 25 Dec): some systems with four or five wormholes, as code's roll.
- **The other places in a system:** moons, comets, the belt and dwarf planets added, and the extras in 3D from their pictures, each looking like its words.
- **The ship's voice:** how it talks to you, when the voice comes in.

## Questions for Russell

None open: the crafting review's answered 26 Dec, the answers in the [concept](concept.md#the-ship).
