# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md), in order: only what's still to do. Done work goes to the [devlog](docs/index.md); each part's detail and risks are in [plan-details.md](plan-details.md); the model's quirks in [llm-tuning.md](llm-tuning.md); setup in [toolchain.md](toolchain.md).

## Golden rules

Everything is checked against [golden-rules.md](golden-rules.md).

## Do next, in order

The whole loop is built and played (devlog, 25 Dec). Russell's way of working from here: make things first, tune later. The next things to make, in his order (25 Dec: each ship's hum, the livelier tunnel and the ship and crew talking done; the models kept off system memory done too, and speed left there: "it's smooth now", back to it only if Russell sees it stutter again; the ship's facing and engines now; each ship's way of travelling and the crew helping with a trouble brought forward from Later, to be made before the tuning); each stops at a quick version he plays once before the next starts. Whether a wait is too long is his to judge in play (no timed tests).

### 1. Now: the ship's facing and its engines, chosen in the yard

The fix for the ring ship flying edge first with its engines out to one side (Russell, 25 Dec): the player chooses which way their ship faces and where its engines sit, in the yard once its shape's made; the game's guess from the picture is where that starts. Kept with the ship; used for flying, the engine glow and the camera (details in plan-details). No model asked. *Done when* Russell has set Halo Wanderer right and flown it, and a ship the guess got right needed no touching. Built (25 Dec), in the Moves stage: two rows, Faces (turn left or right an eighth of a turn, or as the game faced it) and Engines at (four arrows, or where the game put them). Waiting for Russell's play ("For Russell to try"): one round of changes from that play, then the next step.

### 2. Each ship's own take on the tunnel

From the ship sheet's Wormhole effect: the 9B turns the player's words into choices from the tunnel's own settings and effects (code's list, never from nothing: rule 3), tinting and shaping each wormhole's own roll, never replacing it, which is all there is with no storyteller. How the wormhole opens and sounds, which is what that field asks for, is part of it. Asked once, when the ship's made. *Done when* two ships go through the same wormhole and it's plainly not the same trip.

### 3. The 9B invents troubles

Troubles and what's at fault at a place, made up by the 9B from code's dice (the system's facts and a rolled word or two) where code's fixed lists are used now; the lists stay for when there's no storyteller or its answer's late, and for the tests. Code still keeps every fact: what's solved, how a try went, what a cost hits (rule 3). It stops at troubles and faults: costs and extras are in Later. *Done when* Russell has played two systems whose troubles weren't on any list, and they could still be put right.

### 4. Each ship's own way of travelling in a system

Brought forward from Later (Russell, 25 Dec: before the tuning). A new fact on the ship sheet, How it travels, in the captain's own words and kept as written (rule 4); from it the 9B chooses among code's own settings for how the ship looks and sounds as it flies between places (rule 3), asked once when the ship's made, as the tunnel's take is. With no words or no storyteller the ship flies as it does now. *Done when* Russell has flown two ships between places in one system and they plainly don't travel alike.

### 5. The crew help with a system's trouble

Brought forward from Later (Russell, 25 Dec: before the tuning). On the Deal with it screen each head of department can offer one idea of their own for the trouble, worded by the 9B from the trouble's facts and who they are, and says a word on a try of the captain's; taking an idea is a try like any other, and code still rolls how it goes and keeps every fact (rule 3). Three ideas a trouble at most, one a head (rule 1); the screen opens without them and they come in as they're worded (rule 2). *Done when* Russell has put a trouble right on a crew member's idea, and another on his own with their word on it.

### 6. Tuning, later

- **One round on the asking,** with the 9B playing on five seeds, once the steps above are made: the try-out's faults (the judge leaning good, repeats judged good, the teller inventing costs, the mechanics showing), a trouble's title and goal, the teller ending on what's undone, and what play turned up in the resonances' offers and the log's entries (`llm-tuning.md` lists what each round left); then it stops.

- **The crew and the chatter, in that same round** (played and liked, 25 Dec; nothing changed till then; the crew's ideas for a trouble join it once they're built): whether the three crew keep to a written Crew line (rule 4: it often missed before the ask was reworded to treat the line as a quick description; the reworded ask is measured first, `run_tests.py --llm test_live_chatter` against `reports/chatter_live/live-2.md`, and if it still misses the captain's people get an ask of their own); names that are a manner or a joke; the crew saying "captain" where they mean the ship, or crediting a try to themselves; the ship's AI narrating. And in a play: whether twelve bursts a system and one every two minutes are the right amounts, and whether a new system's too quiet at first.

## For Russell to try

- **The ship's facing and engines** (25 Dec): in the yard's Moves stage (the fourth), on a ship whose shape's made. Faces: Turn left and Turn right, an eighth of a turn a press. Engines at: the four arrows move the glow across and up its back. Try Halo Wanderer: turn it face first, put the engines at its hub, launch and fly. And a ship the game got right: does it need touching? Things to judge: whether you can tell which way is forward in the yard (only the engines' glow shows its back), whether eighth turns are fine enough, and whether one engine place is enough.

## Bugs to fix

- **A ring ship faces the wrong way in flight, and the engines sit in the wrong place** (Russell, 25 Dec, seen on Halo Wanderer): fixed by the step "The ship's facing and its engines, chosen in the yard".

## Later

- **Costs and extras the 9B invents** (Russell, 25 Dec), after it invents troubles: a cost only once costs do something (nothing reads them yet), and still a thing code names; an invented extra needs a look of its own in space and on the map, which the sixteen kinds have. Still from code's dice, never from nothing.
- **The wormhole jump tried and changed in the yard:** a stage with variants to try on the spot, as the hum has (25 Dec).
- **How a journey ends** (Russell, 25 Dec: one system plays well now: to decide): turning for home, autopilot back through known systems, the log published.
- **The next system's theme heard near each wormhole,** to choose by ear (2 to 3 more themes made a system); the ship's own theme in each system's music; the log as a web page and read aloud; a ship that refuses or obeys grudgingly; refits. The whole loop's played now: any of these when picked (Russell, 25 Dec).
- **Crew who join and leave** (Russell, 25 Dec) as things happen on the journey: code decides when and who, the 9B only words them.
- **Resonances that grow or sour** (concept, 24 Dec): retold as the journey goes on, only ever as a line added beside the words they were earned with.
- **A found wormhole better than an ordinary one** (Russell, 25 Dec), somehow: to be decided.
- **Crossroads** (Russell, 25 Dec): some systems with four or five wormholes, as code's roll.
- **The other places in a system:** moons, comets, the belt and dwarf planets added, and the extras in 3D from their pictures, each looking like its words.
- **The ship's voice:** how it talks to you, when the voice comes in.

## Questions for Russell

None open: all answered 25 Dec, the answers in the [concept](concept.md#the-ship).
