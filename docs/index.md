---
layout: default
title: Devlog
---

# Devlog

Notes on building [Sympathetic Strings](https://github.com/mtg101/Sympathetic-Strings), newest first. Screenshots, clips and short music excerpts go in `docs/media/`.

<!-- New entries go at the top, under this line. Template:

## YYYY-MM-DD: Short title

What changed, what was learned, what's next.

![caption](media/YYYY-MM-DD-name.webp)
-->

## 2026-12-23: The concept refined, and the sky

Eight questions about the concept, each answered (all as recommended), now in [the concept](https://github.com/mtg101/Sympathetic-Strings/blob/main/concept.md):

- **The sky:** a new layer after the star: background stars, the galaxy's band, nebulae, clusters, far galaxies, a second sun, comets, and now and then a pulsar, a black hole or a supernova as a system's headline. Code rolls what's there; the AI names it and sets its colours; a shader draws it, so it costs nothing to make. Brighter than real space, but only real kinds of thing, and one galaxy whose band lies the same way from every system.
- **Situations:** the AI judges how well an attempt fits the ship and the facts; code rolls the outcome with those odds; the AI tells it. The dice stay code's.
- **Flying:** choose where to go and the ship flies itself, so code sets how long a trip takes and the distance hides the making. Steering by hand only to find the wormhole by ear.
- **When the ship disagrees** it says so and does it anyway. Later: a ship you have to negotiate with.
- **The music proof moves up,** straight after the twenty systems, since the whole loop hangs on it; it tries splitting themes into frequency bands and into separated stems, side by side.
- **The longer mystery** is parked until three linked systems have been played in text.
- **The view and the maps:** the normal view is your ship from outside, moved round and zoomed; a system map and a galaxy map are how you choose where to go, the ship flying itself there. The galaxy is made as it's discovered, from each game's own seed, so every play is different; a wormhole not yet taken is a line to a blank on the map.
- **Games, saves and options,** as in KTBT and WAISAD: a list of games to carry on, start or delete; autosave always, one JSON file a game with what was made for it beside it; Esc to pause, with options.
- **Next:** the first proof, twenty systems in text.

## 2026-12-23: A new project

Sympathetic Strings starts from what [WAISAD](https://github.com/mtg101/WAISAD) showed. There, anything the player said had to be made, so there was no limit on what was wanted: things were named faster than the graphics card could make them. Here the player describes only their ship, and code decides how much each star system has, so the work always runs out. Each system has its own music, and the puzzle is bringing it back.

- **The concept** ([concept.md](https://github.com/mtg101/Sympathetic-Strings/blob/main/concept.md)) is written; its rules are now the [golden rules](https://github.com/mtg101/Sympathetic-Strings/blob/main/golden-rules.md), with three more brought over from WAISAD: measure, don't guess; try the whole thing first; Claude pushes it further.
- **Set up the way WAISAD is:** gdUnit4 tests run headless on the PC and on GitHub on every push; the plan's own check and commit gate; Dependabot; all of GitHub's free security protections; this devlog on GitHub Pages. WAISAD's run log and seeded randomness came over with their tests, the first of code's dice.
- **Next:** refining the concept (six questions, each with a recommendation, in the [plan](https://github.com/mtg101/Sympathetic-Strings/blob/main/plan.md)), then the first proof: twenty systems, written by the AI, read in one go.
