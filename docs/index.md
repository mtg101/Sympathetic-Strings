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

## 2026-12-24: The yard's ship builder, on stand-in makers

Started alongside the jump timing, in a second Claude session: the yard's whole flow first, on fakes, since none of it waits on what the timing finds. Russell's choices: the name and words first, then the stages in a strip under the ship with the sheet open throughout; four sliders and two colours to tweak the blocks; the sheet still typed by hand; each step committed when its tests pass.

- **The makers:** the words model, the painter and the shaper, and the card they share, one heavy job at a time, the model before let go whenever the card changes hands (the switch the plan worries about). Fakes behind each for now, brought over from WAISAD's: the words fake gives any question an answer shaped to its schema, the painter draws a placeholder ship (coloured by the blocks it's shown), the shaper writes blocky or smooth stand-in models as GLB files, read back as real ones will be. **They take as long as the real models** (guesses from WAISAD until the jump timing's numbers go in, loads included), so the yard can be played and the waits felt before any real model; tests run them at no time at all. At most eight jobs wait their turn, so the queue always empties (the golden-rule reviewer caught that repaints, which have no limit, could have stacked up). 11 new tests.
- **Blocks:** the generic ship is now code's block kit, built from six numbers (length, span, engines, bulk, hull and trim colours); its default is the old generic ship. Under the ship in the yard, a strip shows the stages; Build my ship has the words model read the player's words into three layouts (as described, leaner, heavier, from the fake for now), and sliders and colour pickers tweak the one picked. The yard's own blocks are there to tweak while the words are read, and a tweak isn't overwritten when the reading lands: the reading never leaves the player waiting on a blank. The kit's limits and the count of three are code's; a number read outside its range is set to the nearest end and logged, so the real model's strays can be counted. The journey flies the blocks chosen. The painter will start from a flat sketch of the blocks drawn in code. 9 new tests, 110 in all.

## 2026-12-24: The basic game

The plan changed shape first. WAISAD spent a long time testing parts before there was a game to put them in, so the three proofs (twenty systems in text, ten themes by ear, three linked systems) are gone. In their place is a budget every part is measured against: **a wormhole jump makes the next system within 60 seconds**, the time the wormhole and the ship reading its log take. The first job was a game to put the AI into.

- **The title screen,** laid out as KTBT's: the name top left, what the game is lower left, and lower right New game over the latest five games, each with its details on hover; All games grows the panel to every game, to open or delete (two clicks). The starfield behind, the ship turning slowly.
- **The yard:** the ship's name, the player's own words for it (kept as written), and the ship sheet's fields filled in by hand for now: looks, personality and voice, up to four features each with a drawback, the wormhole effect, the hum. A generic ship made by code from plain shapes turns beside them.
- **A system,** rolled by code's dice from the game's own seed: a star (one in five with a companion), 2 to 7 grey planets, sometimes an asteroid belt, 1 to 3 wormholes, and a sky of stars and the galaxy's band from a shader. The ship is seen from outside, the view moved round it and zoomed. The system map sends it anywhere and it flies itself, code setting the time (3 to 18 seconds) and swinging the path wide of the star; the galaxy map shows home and its wormholes as lines to blanks. Wormholes are shut for now.
- **Saves and options:** autosave on every arrival and on closing, one JSON file a game; Esc pauses, with volume and how the view turns.
- **Tests:** 42, headless, on the PC and on GitHub, from the saves and the dice to flying about a system by its map.
- **Next:** a first look, since nothing's been seen drawn yet (headless runs draw nothing); then timing one jump's making on the live models.

The first look found the title's ship wouldn't turn by mouse, the yard scrolled (and the wheel zoomed the ship under it), its fields didn't line up and Launch stayed grey, the view seemed upside down, and F5 opened the game behind VS Code. All fixed but the last; the yard was redone with every field in view and filled with an example ship. Two lessons:
- **A test was writing the player's own settings.** The settings script had a function called `reload`, which is also GDScript's own (recompiling the script, resetting its static variables), so the tests' private settings file quietly became the real one: one test switched "Up and down swapped" on, which is why the view looked upside down. Renamed, and the tests now prove they use their own file.
- **Screens can be checked without a window.** Layout tests lay each screen out headless at 1600 by 900 and look for anything off-screen, words squeezed into a letter a line (the yard's "but", the second bug seen), and fields grown too tall. And on every push GitHub now takes a picture of each screen on a virtual screen (`python tools/shots.py` fetches them). The first pictures found the maps' titles squeezed the same way, which the layout tests now check too; the maps also got a Back button, zooming, turning and moving about, and hide the status panel under their titles.
- **Resonances, an idea of Russell's, into the concept:** the ship sheet's features give way to a keynote written in the yard, then one resonance earned for each system put right (pick one of three, each double-edged, six at most): a roguelike's unique finds, but made and read by the AI. Code says when and how many and rolls what they're made of; the AI words them. Built with situations.
- **A hum, and quiet in the background:** a ship's hum made by code as it plays (no sound file; never a steady tone, after the first try sounded like a buzz: out-of-tune voices beating, the pitch wandering, overtones swelling, breathing on cycles that never line up), generic on the title and in the yard, the ship's own in a journey once it's made; louder under thrust. Its own level in the options, and every sound quiet while the window's behind another (KTBT's, with its lessons). 69 tests.
- **The jump, timed** (24 Dec): one jump's making on the live models (`tools/jump_try.py`) took 97.5 s with the models loaded in turn, but 37.6 s at the dice's most (7 planets, 2 ships) with the 9B, Klein and TripoSR kept on the card: the loads, not the asking, were what ran over. So they're loaded once, before the first jump, and kept. A theme on ACE-Step 1.5 takes 20 s loaded, a whole ship on TRELLIS.2 45 s, both outside the jump. Numbers in `llm-tuning.md`.
- **The yard's ship builder, decided** (24 Dec): the player builds the ship's 3D model in stages (code's blocks, four pictures, a rough then whole shape, one of three looks), choosing and tweaking at each, or skipping with what's there. Planned after the jump timing, on the same models.
- **Open questions answered** (24 Dec): six resonances at most, on top of the keynote; the AI may retell one as it grows or sours, only as a new line beside the original; the ship's own theme inside each system's music is wanted if ACE-Step can do it; a friend's visiting ship is an idea for later, in the concept, not the plan; the longer mystery stays parked.
- **The first look, answered** (24 Dec): Russell played the basic game through. The sky, the view round the ship, F5 coming to the front, the title screen, all six camera views, the fonts, the hum and its muting, the maps and the yard, flying and circling, the words field and its limits, the keynote, the Ship panel and the hover cards all passed. One thing found: triangles in the galaxy band (below).
- **Triangles in the sky:** the galaxy band's clouds showed sharp triangles. The sky's hash worked on big fractional numbers, so two neighbouring cells could work out slightly different values for the corner they share; it's now a whole-number hash (pcg3d), the same from either side, with the sky's seed inside the hash instead of added to the position. Russell checked in play: gone. Every saved journey's sky looks a little different for the same seed now; nothing in it was made by the AI, so nothing kept was lost.
- **What Sol is:** the star hover compared every class to the Sun without saying what it is; it now names Sol, Earth's own star, on every star: a G, yellow, about 5,500 °C.
- **A field for the player's words:** one line boxes couldn't hold what players will write, so every field in the yard is now one standard field: a line at rest (four for their own words), opened over the page to edit the whole, with a count against its limit (name 40, own words 600, the rest 120), so what the AI is fed stays small. A loose Back button the tests had flagged as an orphan was fixed too. 90 tests.
- **The keynote and the Ship panel,** the first of resonances: the yard asks for one keynote (what makes this ship, and what it costs) instead of four features, and S opens the ship's page in space: its words, sheet, keynote and resonances (none until situations). Older saves are upgraded as they're read, every feature kept (the first as the keynote), as the golden-rule reviewer warned they must be. The example keynote is now tied to the music (whale-song pipes that can sing a lost part back, but they only know sad songs), and hovering on a keynote explains what it is and when it counts. Hovers became cards drawn by the game itself, as KTBT's are (Godot's own tooltip couldn't be made to look right): a heading in Orbitron by a brass bar, the words in a column, on solid deep blue with a brass edge. In the yard the keynote got its own section, explained where it's first met, with a full-width row each for what it is and what it costs. (A function named `wrap` broke every script that used the style: GDScript has its own.) 86 tests.
- **Camera views:** six, picked by Russell from suggestions: Free, Chase, Cinematic, Fly-by, Wide and Over the shoulder, a row of buttons on the system screen and C; any drag or zoom hands the view back to Free without a jump. A test was found saving a journey into the player's own saves folder; it uses its own now, and the stray save was removed. Shoulder first looked at the place circled, which pulled the shot sideways; it looks the way the ship points now. Hovering over the status panel explains the star's class (and its companion's). 76 tests.
- **A space font:** Orbitron for the headings and big buttons, Exo 2 for everything else (both SIL Open Font License, from Google Fonts' repository); the layout tests showed the wider headings still fit.
- **Journeys, not games:** what the player sees says journeys ("Save and quit to title" and "…to desktop" in the Esc menu); All journeys is two lines each, the whole sheet on hover. And the window has its own icon: a star with three strings round it.
- **In space nothing sits still:** between trips the ship now circles whatever it's near (Russell's ask). Zooming is over twice as fast, with a Zoom speed option. 59 tests.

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
