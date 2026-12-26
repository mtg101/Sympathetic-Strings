# Sympathetic Strings

> The universe is made of strings, and every star system is a chord. Your ship is the instrument that can hear them.

Sympathetic strings are the ones on an instrument that nobody plays: they sound because others nearby are sounding.

You describe a spaceship and it's built for you: its looks, its voice, its character, what it's good at and what's wrong with it. Together you travel through wormholes into systems nobody has seen, made by AI as you jump. Each has its own music, and something there has broken it. Put it right and the way onward opens.

Your ship keeps the log. When you get home, the voyage becomes a web page you can share: the story, the pictures and the music.

**The ship is yours. The galaxy is the AI's.** Every AI model runs on your own PC, so playing costs nothing and needs no account.

## Where it got to

A personal exploration, built with Claude Code, following on from [When All Is Said and Done](https://github.com/mtg101/WAISAD). Progress is in the [devlog](https://mtg101.github.io/Sympathetic-Strings/).

The whole loop can be played (26 Dec 2026): craft a ship, fly a system, put its trouble right, jump to the next. None of it is tuned yet.

**Your ship**

- A new journey opens on a random ship, written from a roll of the dice; every word of it is yours to change.
- From your words the game paints five pictures to choose between, then makes the one you pick into a 3D model.
- You set its look, its engines, its lights and how it moves; the storyteller chooses first, then you change what you like.
- Its hum is a real sound made from your own words, five to choose between.
- How it flies between places and how its wormholes open are chosen from five takes on what you wrote.
- Three crew come aboard, each with a painted portrait. They and the ship's own AI talk on a channel as you fly.

**The galaxy**

- Every system is rolled by code's dice, then named and described by the storyteller and painted as you arrive.
- Each system has its own music, made a part at a time. Something there has broken it.
- You deal with the trouble in your own words. The storyteller judges what you try, and code rolls how it goes.
- Put it right and the tune comes back whole, a new wormhole rings open, and the system leaves a resonance in your ship.
- Every wormhole's tunnel is its own, and each ship takes it its own way.
- The ship keeps a captain's log, an entry a jump, in its own voice.

**Next**

- Crafting a ship made into one flow, from its words to launch.
- The crew helping with a system's trouble.
- Systems found through a rung-open wormhole made worth the finding.
- The storyteller inventing the troubles.

## The documents

| Document | What's in it |
|---|---|
| [concept.md](concept.md) | What the game is |
| [golden-rules.md](golden-rules.md) | What every plan and change is checked against |
| [plan.md](plan.md) | What's left to build, in order |
| [plan-details.md](plan-details.md) | Each part's own to-dos and risks |
| [architecture.md](architecture.md) | How what's built works |
| [tests.md](tests.md) | How it's tested |
| [running-it.md](running-it.md) | Running the game on your own PC |
| [toolchain.md](toolchain.md) | Every tool used to build it, and how the repo is configured |
| [llm-tuning.md](llm-tuning.md) | What's been learned about asking the models |
| [devlog](docs/index.md) | What happened, newest first |

## Running it yourself

It isn't a release, but you can run it: with stand-in AI it needs only Godot, and with the real models a Windows PC with a good NVIDIA card. [running-it.md](running-it.md) says how.

## Running the tests

Godot 4.7.2 with its path in `tools/godot_path.txt`, then `python tools/run_tests.py`. Full setup in [toolchain.md](toolchain.md).

## Licence

Code under the [GNU GPL v3](LICENSE); documentation and original creative work under [CC BY-SA 4.0](LICENSE-ASSETS.md).
