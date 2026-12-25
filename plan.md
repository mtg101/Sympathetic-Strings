# Sympathetic Strings: Plan

What's left to build for [Sympathetic Strings](concept.md), in order: only what's still to do. Done work goes to the [devlog](docs/index.md); each part's detail and risks are in [plan-details.md](plan-details.md); the model's quirks in [llm-tuning.md](llm-tuning.md); setup in [toolchain.md](toolchain.md).

## Golden rules

Everything is checked against [golden-rules.md](golden-rules.md).

## Do next, in order

**The aim:** a game you can start, save and fly about in, never waiting on a blank. Whether a jump takes too long is Russell's to judge in play (25 Dec: no timed tests).

### 1. Now: the game itself

What you do in a system (Russell, 25 Dec), a quick version of all of it played end to end before any part's tuned. The core loop first (trouble, music back, wormhole open, jump), resonances layered on after (Russell, 25 Dec):

1. **Situations:** code rolls one trouble a system, its three parts held at three of its places; at each you type what you try (a box in space), the AI judges how well it fits, code rolls the outcome, the AI tells it; what it costs (damage, a passenger) shown, kept by code. A part won lights a string on the console (no music yet). The first system says what to do.
   - **The trouble, code's:** a table of troubles, three places holding the parts, a table of costs; kept in the save.
   - **The trouble in words:** a layer after the extras, the 9B wording the trouble and what's wrong at each of the three places.
   - **Dealing with it at a place:** a box to type in, the judge, code's roll, the telling, never stuck (sour after three tries); the cost kept and shown.
   - **The strings and the first system's hint:** three strings on the status panel, lit as parts come back.
   - **One round on the asking,** with the 9B playing on five seeds: the try-out's faults (the judge leaning good, repeats judged good, the teller inventing costs, the mechanics showing); then it stops.
2. **The music:** each system's theme made a part at a time, thin on arriving, each part heard again as it's won. The riskiest step (the 9B, Klein and the music model taking turns on the card in the game), second only because it needs situations to hand its parts back (rule 6); its timing watched from the start.
3. **The wormhole opens:** with the situation solved and all three strands back, the wormholes out appear and unlock (Russell, 25 Dec: no steering by hand); till then they're hidden, the way back open.
4. **Resonances:** a system put right leaves one in your ship, your pick of three (made before the last part comes back, so there's no wait), each with an upside and a cost.
5. **The log:** the captain's log of what happened, read in the game.

Each step stops at its quick version, played once by Russell (one round on the asking at most), before the next starts.

*Done when* Russell has put one system right, from its trouble to the resonance picked, seen the wormholes appear, jumped, and read the log of it.

## Bugs to fix

- **A ring ship faces the wrong way in flight** (Russell, 25 Dec, seen on Halo Wanderer): it flies edge first, rolling like a wheel, its hub's engines out to one side. Not now: fixed when the ships are next worked on (details in plan-details).

## Later

- **Extras the 9B invents** (Russell, 25 Dec, "later in concept maybe"): things beyond code's list; still from code's dice (say two rolled words the 9B builds a thing from), never the AI picking from nothing.
- **How a journey ends** (Russell, 25 Dec: decide once one system plays well): turning for home, autopilot back through known systems, the log published.
- **The next system's theme heard near each wormhole,** to choose by ear (2 to 3 more themes made a system); the ship's own theme in each system's music; the log as a web page and read aloud; a ship that refuses or obeys grudgingly; refits. All after the first whole loop plays (Russell, 25 Dec).
- **The ship's remarks while flying,** written ahead.
- **More and fewer wormholes** (Russell, 25 Dec): some systems with one (a dead end, only the way back), some with four or five (a crossroads), as code's roll; every system has two or three now.
- **The other places in a system:** moons, comets, the belt and dwarf planets added, and the extras in 3D from their pictures, each looking like its words.
- **A Random ship in the yard** (Russell, 25 Dec): one more choice beside the ready-written ships to start from; the 9B writes a new ship on the spot, from code's dice.
- **The ship's hum:** the kind of hum it has, set from your words, heard as you choose.
- **The ship's wormhole jump:** the kind of jump it makes (how it opens and sounds, and its own touch on the tunnel), set from your words, seen as you choose; the tunnel itself stays each wormhole's own (code's roll, 25 Dec).
- **The ship's voice:** how it talks to you, when the voice comes in.

## Questions for Russell

None just now.
