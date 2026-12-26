# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md), in order: only what's still to do. Done work goes to the [devlog](docs/index.md); each part's detail and risks are in [plan-details.md](plan-details.md); the model's quirks in [llm-tuning.md](llm-tuning.md); setup in [toolchain.md](toolchain.md).

## Golden rules

Everything is checked against [golden-rules.md](golden-rules.md).

## Do next, in order

Make things first, tune later. Each step stops at a quick version Russell plays once before the next starts; whether a wait is too long is his to judge in play.

### 1. Now: the ship-crafting flow reviewed

The yard made one flow from words to launch. One round of these jobs, in order, then it stops (details and risks in plan-details). *Done when* Russell has built a ship without asking what to do next; if he can't, what stopped him is the next round's list, agreed before it starts.

- **Nothing made after launch.** Every stage is now done, in order, before launch (built 26 Dec, waiting below), so what was made in flight for a ship that left early comes out with its tests: the shape, hum, wormhole take, crew and faces (no older journeys are kept: Russell, 26 Dec). For: one way a ship is made, not two.
- **Larger previews for the wormhole and the way of travelling.** The take pointed at or picked shown large where the ship is (the wormhole filling that space, the way of travelling on the player's own ship), the five staying as small buttons with their lines. For: telling five takes apart.
- **The facing and engines' buttons,** which work but aren't easy to follow, gone through once the rest is laid out.

### 2. The crew help with a system's trouble

On the Deal with it screen each head of department, shown by their portrait, can offer one idea of their own for the trouble, worded by the 9B from the trouble's facts and who they are, and says a word on a try of the captain's; taking an idea is a try like any other, and code still rolls how it goes and keeps every fact (rule 3). Three ideas a trouble at most, one a head (rule 1); the screen opens without them and they come in as they're worded (rule 2). *Done when* Russell has put a trouble right on a crew member's idea, and another on his own with their word on it.

Built 26 Dec beside the crafting review (the [devlog](docs/index.md); what's left of it in plan-details, Situations): it stops here for Russell's play, under For Russell to try.

### 3. Found systems are better: a first pass

A system reached through a Resonance wormhole is worth the finding (Russell, 26 Dec). Two things, each code's to decide (rule 3). It's uncharted: its star and places come with no names, and the captain names them, kept as written (rule 4) and used in the log and on the channel; unnamed, a place shows as code labels it, so nothing waits on the naming (rule 2). And its resonance is a better pick: five offers where an ordinary system gives three (rule 1: five, no more), still one taken. *Done when* Russell has rung a wormhole open, named what he found there, and says the finding was worth the fixing.

### 4. The 9B invents troubles

Troubles and what's at fault at a place, made up by the 9B from code's dice (the system's facts and a rolled word or two) where code's fixed lists are used now; the lists stay for when there's no storyteller or its answer's late, and for the tests. Code still keeps every fact: what's solved, how a try went, what a cost hits (rule 3). It stops at troubles and faults: costs and extras are in Later. *Done when* Russell has played two systems whose troubles weren't on any list, and they could still be put right.

### 5. Tuning, later

One round, once the steps above are made: each ask changed once at most, measured before and after on the same seeds (a trouble with the 9B playing five seeds), then it stops. The numbers each earlier round left are in `llm-tuning.md`. A line marked *if play shows it* is left alone unless Russell's seen it.

- **Dealing with a trouble** (changed in play, never measured): the judge leaning good, and judging a repeat good; the teller inventing costs or making them last for ever; the mechanics showing ("the dice say"); the teller echoing the try, or ending on what's undone; a trouble's title and goal.
- **The crew and the channel:** first, whether the three keep to a written Crew line (rule 4): the reworded ask measured (`run_tests.py --llm test_live_chatter` against `reports/chatter_live/live-2.md`); if it still misses, the captain's people get an ask of their own. Then names that are a manner or a joke; "captain" said where the ship's meant; a try credited to themselves; the ship's AI narrating. The crew's help with a trouble (`llm-tuning.md`, 26 Dec; `reports/crew_ideas_live/ideas-1.md`): ideas that leave the person's department for someone else's thing, or run past 18 words; a word that retells the try or says what should have been done.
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

**Every stage before launch** (built 26 Dec). Passes when you can't launch a ship that isn't whole, and never wonder why.

- Craft a ship: each Next stays grey till its stage has its choice, and the stage names along the top tick as they're done.
- At Shape: Next waits for the finished shape, and the stage says about how long is left.
- At Hum, Movement and Wormhole: the first take is already picked; pick another to change it.
- Hover Launch before the end: it lists the stages still to do. It lights up after Crew, once the faces are painted.
- Go back to the words, change the Hum line, craft again: the Hum line on the page goes back to being made, and Launch waits for it.
- Change the description: the pictures are painted afresh and every stage after is gone through again.
- Look at: whether the Shape wait is bearable, and whether the time left is about right.

**The crew help with a trouble** (built 26 Dec). Passes when you've put one place right on a crew member's idea, and another on your own with their word on it.

- Fly to a place the trouble sends you and press Deal with it (T): the screen opens as before, with "Your crew are thinking it over…" above the box.
- A second or two on (longer if the storyteller has to load), three cards appear, each a face, a name and an idea; hover one for the whole idea.
- Press a card: it's tried as theirs ("…'s idea" over your bubble), and its card goes.
- Type a try of your own: after it's told, one of the crew says a line under it.
- Look at: whether the ideas make you stop thinking of your own, whether the three read alike, and whether the shorter talk (while cards show) is too cramped.

## Bugs to fix

None known.

## Later

- **Extras the 9B invents** (Russell, 25 Dec), after it invents troubles: an invented extra needs a look of its own in space and on the map, which the sixteen kinds have. Still from code's dice, never from nothing. (Costs it invents: dropped, Russell, 26 Dec.)
- **The captain's log as a web page to share** (Russell, 26 Dec: "we do need" it): a journey's log written out as one page a player can send to someone, made by code from the entries already kept (nothing new asked of a model, nothing online while the game's played: rule 7).
- **How a journey ends** (Russell, 25 Dec: one system plays well now: to decide): turning for home, autopilot back through known systems, the log published.
- **The ship's own theme in each system's music;** the log read aloud; a ship that refuses or obeys grudgingly; refits. The whole loop's played now: any of these when picked (Russell, 25 Dec). (The next system's theme heard near each wormhole: dropped, Russell, 26 Dec.)
- **Crew who join and leave** (Russell, 25 Dec) as things happen on the journey: code decides when and who, the 9B only words them.
- **Resonances that grow or sour** (concept, 24 Dec): retold as the journey goes on, only ever as a line added beside the words they were earned with.
- **More for found systems,** after the first pass (Russell, 26 Dec): a found system as an echo of the one that opened it (its music a variation, its trouble a twist), a way into larger troubles that run across systems; and another ship met there, one of your own earlier journeys' with its crew on the channel.
- **Crossroads** (Russell, 25 Dec): some systems with four or five wormholes, as code's roll.
- **The other places in a system:** moons, comets, the belt and dwarf planets added, and the extras in 3D from their pictures, each looking like its words.
- **The ship's AI true to its personality** (Russell, 26 Dec, in place of a spoken voice): on the channel and when a trouble's dealt with, the ship's AI behaves as the personality written for it in the yard says, not only talks in its manner. Its words are the 9B's; what it does and how a try goes stay code's (rule 3).

## Questions for Russell

None open: the crafting review's answered 26 Dec, the answers in the [concept](concept.md#the-ship).
