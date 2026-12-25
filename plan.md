# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md), in order: only what's still to do. Done work goes to the [devlog](docs/index.md); each part's detail and risks are in [plan-details.md](plan-details.md); the model's quirks in [llm-tuning.md](llm-tuning.md); setup in [toolchain.md](toolchain.md).

## Golden rules

Everything is checked against [golden-rules.md](golden-rules.md).

## Do next, in order

**The aim:** a game you can start, save and fly about in, never waiting on a blank. Whether a jump takes too long is Russell's to judge in play (25 Dec: no timed tests).

### 1. Now: the game itself

Putting a system right is one thing (Russell, 25 Dec): you arrive hearing one part of its theme; its trouble sends you to two places (later a varying number), each dealt with in your own words bringing back another part; with the tune whole, its new wormhole is revealed and you pick a resonance. A quick version of all of it played end to end before any part's tuned. All of it is built (25 Dec: the places, the music, the way on, resonances, the log); what's left, in order:

1. **Russell plays the whole loop,** once: a system put right, its resonance, its new wormhole, a jump, the log read ("For Russell to try" says what to look for); what it turns up is written down for the round on the asking.
2. **One round on the asking,** with the 9B playing on five seeds: the try-out's faults (the judge leaning good, repeats judged good, the teller inventing costs, the mechanics showing) and the game's own asking, in it unmeasured (a trouble's title and goal: a thing to fix, or still mood; the teller ending on what's undone; the resonances' offers, only what play turns up (they've had their one round: `llm-tuning.md`); the log's entries, only what play turns up (they've had their one round too); anything Russell's play turned up); then it stops.

Nothing's tuned before the play, and the round on the asking is one round.

*Done when* Russell has put one system right, from its trouble to the resonance picked, found its new wormhole, jumped, and read the log of it.

## For Russell to try

What's built and not yet played (25 Dec); each comes out of this list once tried. What a play turns up is written down for the round on the asking: nothing on situations changes till the whole loop plays, unless it stops play.

- **Putting a system right, played** (a new journey, so its systems are worded with goals; a screenshot of the Deal with it screen helps most, it's not been seen by Claude):
  - **A goal to fix:** at a ringed place, T. Is there a title, a problem naming who or what's at fault, and a "Goal:" line starting with a verb, or is it still only mood?
  - **Where to go:** does the system map ring the two places and say where to go, and do the three strings show one lit, two lost?
  - **Several tries:** a place needs three helping tries (six at most, then sour). Try a sensible idea, a silly one, one using your keynote, and the same one twice (a repeat should be poor): do the colours and the hover match?
  - **The teller circles back:** does each telling end on what of the goal is still undone?
  - **The screen:** what you can use, the talk, the dashboard: anything cramped, cut off or hard to read?
  - **Flying there:** no crawl at the end of a trip.
  - **Bad words kept:** a goal or telling that reads badly, word for word, for the round on the asking.
- **The music, played** (needs ACE-Step set up as running-it.md says; this PC has it):
  - **Heard on arriving:** in a new system, does its music come in (about half a minute after arriving, a line saying so), one part only? Is the wait a bother?
  - **A part back:** put a place right: does its part swell in, and can you tell it's joined? A sour one (six tries): does it sound wrong enough, or just bad?
  - **Together:** do the three parts sound like one tune, in time and in key? Does the loop turn over without a jolt (45 s)?
  - **The pictures' wait:** the music's made before a new system's maps and pictures: is the place you're at too slow to get its picture now?
  - **Levels:** the music against the hum; Options has a Music level.
  - **Going back:** jump away and back: the same tune, at once.
  - **Five to listen to without playing:** `reports/theme_live/live-2/` (three files a system); the words behind them in `live-2.md`.
- **A way on found** (a new journey: older ones keep the wormholes they had):
  - **Home:** one or two wormholes out, open from the start.
  - **A dead end:** some systems you jump into have only the way back (about one in three): is that clear, or does it feel broken?
  - **Put right:** with the third part back, does a new wormhole appear in space and on both maps, the ship saying so? Does the moment land, or want more?
  - **Through it:** fly there, Here (P) says how it was found, and jump.
- **A resonance, picked:**
  - **The pick:** put a system right and close the telling: do three offers open, each a gift and a cost you can tell apart? Do they read as of this system, and as things your ship could have?
  - **Later:** Esc puts it off; the A resonance button (R) brings it back. Leave it behind takes none.
  - **Kept:** it's on the Ship page (S), and in the next system's Deal with it screen under what you can use. Try something that leans on it: does the judge notice?
  - **Bad words kept:** an offer that reads badly, contradicts your ship or repeats your keynote, word for word, for the round on the asking.
- **The captain's log, read** (needs a jump: an entry's written about each system as you leave it):
  - **The page:** Log (L) after a jump: is there an entry for the system you left, with a picture of it, and Hear its music playing its theme as it stands now (this system's comes back when you close the page)?
  - **The facts first:** straight after a jump the entry is code's plain list of what happened; a few seconds on (the page open or not) it's the ship's own words. Is the plain one a bother to see?
  - **The voice:** does it sound like your ship (the yard's personality field), with an opinion of what you did? Does it say anything that didn't happen, or call you he or she?
  - **Going back:** jump back through a system: the new entry should tell only what's new (or that you passed through).
  - **Five to read without playing:** `reports/log_live/live-2.md`.
- **The extras in space:** fly to a station, wreck, beacon or other extra (System map, M). Does each look like what it's called, is it the right size beside the ship and its planet, and does its name sit clear above it? Not yet seen by anyone: the alien artefact and the research outpost as changed after the check sheet.
- **The extras on the system map:** can you tell the marks apart and pick them, even close in by the star? Only one of the sixteen has been seen, small, in GitHub's picture.
- **A random ship, on the stand-in AI** (`godot --path . -- --fake`): in the yard, Start from, A random ship. It should fill every field with a plain ship from the dice; ask first if you've typed anything; keep what you type while it's being written.
- **A random ship, with the real 9B:** the same, played. Is the ship any good (a shape a painter can draw, a name that isn't dull, a keynote worth having)? How long is the wait, the first time and after? What happens if you ask while pictures are being painted? None of this is known yet.
- **The ten-seed measure** (Claude runs it when the card's free; you judge the sheet): are the ten ships told apart by their pictures?

## Bugs to fix

- **A ring ship faces the wrong way in flight** (Russell, 25 Dec, seen on Halo Wanderer): it flies edge first, rolling like a wheel, its hub's engines out to one side. Not now: fixed when the ships are next worked on (details in plan-details).

## Later

- **Troubles the 9B invents** (Russell, 25 Dec): not from code's table; still from code's dice (the system's facts and a rolled word or two to build on), never the AI picking from nothing (rule 3).
- **Extras the 9B invents** (Russell, 25 Dec, "later in concept maybe"): things beyond code's list; still from code's dice (say two rolled words the 9B builds a thing from), never the AI picking from nothing.
- **How a journey ends** (Russell, 25 Dec: decide once one system plays well): turning for home, autopilot back through known systems, the log published.
- **The next system's theme heard near each wormhole,** to choose by ear (2 to 3 more themes made a system); the ship's own theme in each system's music; the log as a web page and read aloud; a ship that refuses or obeys grudgingly; refits. All after the first whole loop plays (Russell, 25 Dec).
- **The ship and crew talking** (Russell, 25 Dec): the chatter heard in the wormhole made a regular thing in a system: remarks on what they see as they fly, on how a situation's going and how you handled it, in the ship's own voice; written ahead or between tries so it never makes you wait (rule 2), a budget a system (rule 1), never contradicting the ship's own words (rule 4).
- **Resonances that grow or sour** (concept, 24 Dec): retold as the journey goes on, only ever as a line added beside the words they were earned with.
- **A found wormhole better than an ordinary one** (Russell, 25 Dec), somehow: to be decided.
- **Crossroads** (Russell, 25 Dec): some systems with four or five wormholes, as code's roll.
- **The other places in a system:** moons, comets, the belt and dwarf planets added, and the extras in 3D from their pictures, each looking like its words.
- **A Random ship in the yard** (Russell, 25 Dec; a side job beside the Now step): built and tested on the stand-in AI. Left: the live measure, when the card's free (ten seeds written by the 9B and painted by Klein; *done when* the ten are told apart by their pictures; the measure also counts how often code has to tidy a cost that begins "but", which the asking should prevent), then one round on the prompt at most, and it stops.
- **The ship's hum:** the kind of hum it has, set from your words, heard as you choose.
- **The ship's wormhole jump:** the kind of jump it makes (how it opens and sounds, and its own touch on the tunnel), set from your words, seen as you choose; the tunnel itself stays each wormhole's own (code's roll, 25 Dec).
- **The ship's voice:** how it talks to you, when the voice comes in.

## Questions for Russell

None just now.
