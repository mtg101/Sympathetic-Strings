# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md), in order: only what's still to do. Done work goes to the [devlog](docs/index.md); each part's detail and risks are in [plan-details.md](plan-details.md); the model's quirks in [llm-tuning.md](llm-tuning.md); setup in [toolchain.md](toolchain.md).

## Golden rules

Everything is checked against [golden-rules.md](golden-rules.md).

## Do next, in order

The whole loop is built and played (devlog, 25 Dec). Russell's way of working from here: make things first, tune later. The next things to make, in his order (25 Dec: each ship's hum and the livelier tunnel done; the chatter next, then the models kept off system memory); each stops at a quick version he plays once before the next starts. Whether a wait is too long is his to judge in play (no timed tests).

### 1. Now: the ship and crew talking, always showing

The ship's own chat channel, like a crew's Slack or Discord (Russell, 25 Dec), always showing: the ship's AI the most frequent talker, in the personality on its sheet, and a few crew, talking about what's happening (what they see, how a trouble's going, how you handled it) and about ordinary life aboard (the job, home, food). The tunnel shows its lines in the same place. The quick version, in this order (detail and risks in [plan-details.md](plan-details.md#the-jump)):

- **The crew:** made once as the journey starts: code rolls how many and each one's job, manner and the thing they go on about; the 9B names and words them from your ship's words, never against them (rule 4); kept in the save, shown on the Ship page.
- **The channel:** a panel with the last few messages, each with its speaker's name; code's plain lines with no storyteller.
- **A burst at a time:** one ask gives three to five messages; code rolls who speaks and about what (rule 3), from what's just happened or a rolled everyday topic.
- **Only when the card's free:** asked only when no maker is working or waiting, and never queued; so many bursts a system and no more (rule 1).
- **Two bursts kept ready:** everyday talk doesn't depend on where you are, so two bursts are made ahead when the card's free and shown when it isn't (arriving, the jump), so the channel isn't dead just when a new system opens (rule 2).
- **What they remember:** one shared memory, all code's: the last messages shown, and the journey's facts (the log's entries, the trouble, how tries went). Nothing remembered person by person yet.

*Done when* Russell has flown a system and a jump with the chatter running and it read as his ship's. It stops there: each person's own memory, and any tuning of who says what, only if that play asks for it.

### 2. The models kept off system memory

When the 12 GB card fills, a model spills into system memory and crawls (Russell, 25 Dec; seen twice: a theme that never finished before the music server's offload switch, and a hum that took 206 s against 7 with the 9B still on the card). Where Russell's noticed it (25 Dec): most in the wormhole tunnel, and when newly in a system; the yard's generally fine but still to check. So everywhere's checked. Measure first: what's on the card, and what's spilled, as each maker takes its turn through a real play: the yard (the hums add the music model there, beside the painter and the shaper), the tunnel, arriving, and a system being made. Then make each hand-over leave room before the next model loads. *Done when* a play from the yard through a jump shows no maker's job run with the card full. It stops at one round of measuring and fixing.

### 3. Each ship's own take on the tunnel

From the ship sheet's Wormhole effect: the 9B turns the player's words into choices from the tunnel's own settings and effects (code's list, never from nothing: rule 3), laid over each wormhole's own roll, which is all there is with no storyteller. How the wormhole opens and sounds, which is what that field asks for, is part of it. Asked once, when the ship's made. *Done when* two ships go through the same wormhole and it's plainly not the same trip.

### 4. The 9B invents troubles

Troubles and what's at fault at a place, made up by the 9B from code's dice (the system's facts and a rolled word or two) where code's fixed lists are used now; the lists stay for when there's no storyteller or its answer's late, and for the tests. Code still keeps every fact: what's solved, how a try went, what a cost hits (rule 3). It stops at troubles and faults: costs and extras are in Later. *Done when* Russell has played two systems whose troubles weren't on any list, and they could still be put right.

### 5. Tuning, later

- **One round on the asking,** with the 9B playing on five seeds, once the steps above are made: the try-out's faults (the judge leaning good, repeats judged good, the teller inventing costs, the mechanics showing), a trouble's title and goal, the teller ending on what's undone, and what play turned up in the resonances' offers and the log's entries (`llm-tuning.md` lists what each round left); then it stops.

## For Russell to try

What's built and not yet played or looked at (25 Dec); each comes out of this list once tried. What a play turns up is written down for the round on the asking.

- **The hum's loop, changed since you heard it** (25 Dec): the game now asks for 12-second hums, not 16 (two of three came out pulsing on the beat at 16), and loops 9 seconds of each with the soft start and dying end cut off. Listen for the join coming round, and whether 9 seconds is too short to live with.

## Bugs to fix

- **A ring ship faces the wrong way in flight** (Russell, 25 Dec, seen on Halo Wanderer): it flies edge first, rolling like a wheel, its hub's engines out to one side. Not now: fixed when the ships are next worked on (details in plan-details).

## Later

- **Costs and extras the 9B invents** (Russell, 25 Dec), after it invents troubles: a cost only once costs do something (nothing reads them yet), and still a thing code names; an invented extra needs a look of its own in space and on the map, which the sixteen kinds have. Still from code's dice, never from nothing.
- **Each ship's own way of travelling in a system** (Russell, 25 Dec): its own effect as it flies between places, made from a new fact on the ship sheet (how it travels), as the hum and the tunnel are from theirs.
- **The wormhole jump tried and changed in the yard:** a stage with variants to try on the spot, as the hum has (25 Dec).
- **How a journey ends** (Russell, 25 Dec: one system plays well now: to decide): turning for home, autopilot back through known systems, the log published.
- **The next system's theme heard near each wormhole,** to choose by ear (2 to 3 more themes made a system); the ship's own theme in each system's music; the log as a web page and read aloud; a ship that refuses or obeys grudgingly; refits. The whole loop's played now: any of these when picked (Russell, 25 Dec).
- **Resonances that grow or sour** (concept, 24 Dec): retold as the journey goes on, only ever as a line added beside the words they were earned with.
- **A found wormhole better than an ordinary one** (Russell, 25 Dec), somehow: to be decided.
- **Crossroads** (Russell, 25 Dec): some systems with four or five wormholes, as code's roll.
- **The other places in a system:** moons, comets, the belt and dwarf planets added, and the extras in 3D from their pictures, each looking like its words.
- **The ship's voice:** how it talks to you, when the voice comes in.

## Questions for Russell

None stops the chatter being started. Each has Claude's pick, which is what gets built unless you say otherwise.

- **A ship's take on the tunnel: how far can it go?** Pick: it tints and shapes the wormhole's own tunnel (a colour of its own pulled in, its speed, its twist, one effect of its own), never replaces it, so wormholes stay told apart.
- **The crew: set people, or made for each ship?** Pick: made for each ship, once, from code's dice and your ship's words (as a random ship is), then kept for the whole journey: every ship gets its own crew, and they can't clash with what you wrote. (The other way: one fixed crew written by hand, the same on every ship: better written, but a whale's crew and a cube's would be the same people.)
- **How many crew?** Pick: three, beside the ship's AI: enough for a conversation, few enough to tell apart and to fit in a small ask.
- **A ship you wrote as having no crew, or a crew of your own?** Pick: a Crew line on the sheet (120 letters, empty by default). Empty: three are rolled. Filled in: the 9B makes the crew from your words. "None": the ship's AI talks alone, to you.
- **Remembered person by person, or one memory?** Pick: one shared memory for the first version (the last eight or so messages, and the journey's facts from code), with each person's fixed card (name, job, manner, their thing) keeping them themselves. A line or two each of their own (a running joke, a grudge) only if they read flat in play: it's more to keep small and more for the 9B to contradict.
- **The channel: where on the screen, and how much?** Pick: a narrow panel at the lower left, the last four messages, each fading in a few seconds apart as if typed; the whole channel on a page of its own (a key), keeping the last 200. A burst when something happens (arriving, a try's outcome, a part back, a resonance picked) and one of everyday talk every two minutes or so, twelve bursts a system at most; then they've gone quiet till something happens.
- **May the chatter bring the storyteller onto the card?** Pick: yes, but only when nothing else is working or waiting: the next thing you're likely to do in a made system is a try, which wants the 9B there anyway, so the chatter keeps it warm. (The other way: only when the 9B already holds the card, which is quieter but never costs the painter a reload.)
