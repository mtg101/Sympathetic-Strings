# Sympathetic Strings

> The universe is made of strings, and every star system is a chord. Your ship is the instrument that can hear them.

Sympathetic strings are the ones on an instrument that nobody plays: they sound because others nearby are sounding.

You describe a spaceship and it's built for you: its looks, its voice, its character, what it's good at and what's wrong with it. Together you travel through wormholes into systems nobody has seen, made by AI as you jump. Each has its own music, and something there has broken it. Put it right and the way onward opens.

Your ship keeps the log. When you get home, the voyage becomes a web page you can share: the story, the pictures and the music.

**The ship is yours. The galaxy is the AI's.** Every AI model runs on your own PC, so playing costs nothing and needs no account.

## Where it got to

A personal exploration, built with Claude Code, following on from [When All Is Said and Done](https://github.com/mtg101/WAISAD). Progress is in the [devlog](https://mtg101.github.io/Sympathetic-Strings/).

- **Built** (24 Dec 2026, its first look passed): the basic game: a title screen with saved journeys, the yard (the ship as text fields with its keynote, a generic ship shape), and a system rolled by code's dice to fly about, with the system and galaxy maps (zoomed and turned), six camera views, the Ship panel (S), the ship's hum made by code, and the Esc menu with its options. F5 in VS Code plays it. One jump's making was timed at 37.6 s outside the game (24 Dec 2026); in the game it's judged in play. The yard's ship builder runs end to end on stand-in AI, made from the player's words alone (pictures, then a 3D model, each a choice; 24 Dec 2026), and the real models made five odd ships (a cube, a sphere, a needle, a ring, a whale) from words alone. Klein paints the yard's pictures, cut out on black, and TRELLIS.2 makes the whole 3D shape, faced from its picture, for real; its look is a step of its own (24 Dec 2026). The basic yard is done (24 Dec 2026): its look and how it moves are steps of their own. A system gets its names and looks from the local 9B while you fly, its star churning and its planets painted from those words (25 Dec 2026). You can jump through a wormhole to a new system made as you go (25 Dec 2026). Every place has a painted picture, and each system has a trouble to put right: two places to go, each dealt with in your own words, judged by the storyteller with code rolling how it goes (25 Dec 2026, not yet tuned). The yard can roll a random ship. Each ship has its own hum, a real sound made from the Hum you write for it, five to choose between in the yard (25 Dec 2026). Every wormhole's tunnel is its own, bending and shifting colour, and you can turn and roll your view in it (25 Dec 2026). Each system has its own music, made a part at a time on your own card, a part coming back with each place put right (25 Dec 2026, not yet tuned), with the tune whole a new wormhole is rung open, and the system leaves a resonance in your ship, your pick of three (25 Dec 2026). The captain's log, an entry a jump in the ship's own voice, read in the game (25 Dec 2026). All of it played through by Russell (25 Dec 2026). The ship's crew (three heads of department, made in the yard) and its chat channel, always on screen: the ship's AI and crew talking as you fly (25 Dec 2026). Which way the ship faces and where its engines sit are yours to set in the yard (26 Dec 2026). How wormholes open and run for your ship is chosen in the yard too, five takes on your own words (26 Dec 2026).
- **Next:** the last of the yard's stages re-cut (Engines, Movement and Look as sliders are in, the storyteller choosing first in each; each ship's own way of travelling to come; the crew's portraits are in too), the ship-crafting flow reviewed, the crew helping with a system's trouble, found systems made better, then the storyteller inventing troubles. Tuning comes later.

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
