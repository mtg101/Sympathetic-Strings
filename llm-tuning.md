# Sympathetic Strings: LLM tuning

What's been learned about asking the local models: what each is asked, how answers were measured, what changed and by how much. Golden rule 8: every change is measured before and after.

What WAISAD learned about the same model is in its own `llm-tuning.md`; the parts worth knowing go here when they're first used.

## 2026-12-26: Each ship's way of travelling (two runs, one change)

The 9B chooses, from code's lists, what a ship leaves behind, has round it and shows as it sets off and arrives, its colour and what its hum does, from the sheet's How it travels (`travel_take.gd`); code's dice make five takes of that reading and the 9B writes a line for each. Measured on twelve ships' words (the six starting ships and six written to be harder), `run_tests.py --llm test_live_travel`, reports in `reports/travel/`.

| | travel-1 | travel-2 (kept) |
|---|---|---|
| Readings of use | 12 of 12 | 12 of 12 |
| Ships offered five takes | 10 of 12 | 12 of 12 |
| Lines naming a colour or thing the take hasn't | "teal bubbles" on two ships (the ask's own example) | none copied from the ask |
| The reading, the five lines | 0.8 s, 1.1 s | 0.7 s, 1.2 s |

What changed between them: the example line came out of the lines' ask (its "teal bubbles" turned up on Old Mother's gold bubbles and the Eel's line of light), and a trail's weight (faint, heavy) was added as code's dice alone, since two ships whose words settled nearly everything had only four takes that could differ (its length, short or long, was added after the run for the same reason: a ship whose words settle every part still gets five). The round stops there.

What the reading gets right: smoke for the Whaler, sparks for the Halo Wanderer, bubbles in gold for Old Mother, a red line for The Long Quiet, flakes for a ship shedding leaves, motes for fireflies, a flash and a rising hum for "Gone in a flash, with a scream that climbs", a bubble round Pearl, and nothing at all for "Just goes" (so its five are code's dice).

Left for the tuning round: gaps filled with guesses, as in the tunnel's take: a hushed hum on seven ships of twelve (the words speak of sound on two), white where no colour's named, a line of light where the words name no trail (the Hive, the Eel, Anvil); `spoken_of` naming sound where the words don't; grey has no colour of its own; a line sometimes says more than its take has ("leaving no trailing sparks" on a take with sparks).

The random ship's ask gained a `travel` part the same day (one short phrase on what it leaves behind it or has round it), measured on its ten seeds (`reports/random_ship/travel-after.md`, against `crew-after-2.md`): all ten ships have the phrase, 5 flags where there were 8 (the same kinds: a description not beginning with the name, a shape not said), 2.2 s a ship. Left for the tuning round: nine of the ten phrases begin "It leaves a trail of", and several name things no list has (biscuits, birds, vines), which the take then reads as the nearest thing or nothing.

## 2026-12-26: The crew's portraits (one round on the frame)

Klein asked for a head-and-shoulders portrait of each crew member (`portrait.gd`'s `ask`: code's frame round the name, department and line, the Crew line and the ship's description; 384 px, 2 steps, kept whole). Measured on 21 portraits, the same people and seeds both times: three crew written by hand for each of the six starting ships (so only the painter's asking is measured), and three harder (a repair robot, a cat, a swarm of fireflies). `run_tests.py --llm test_live_portraits`; the sheets and what each was asked are `reports/portraits/portraits-1.png`/`.md` and `portraits-2`.

| | The person first, the ship's words last (kept) | The ship's words first, "this picture is not of the ship" |
|---|---|---|
| Painted | 21 of 21 | 21 of 21 |
| A face, head and shoulders, dark ground, no text | 21 | 20 (one with lettering on a collar) |
| The ship in the picture | 6 (Halo Wanderer's ring round all three heads, Old Mother's whale under two, the cat in its saucer) | 12 (the Hive's cube behind three, Pearl's sphere round three, the ring round three, the whale on three) |
| The harder three | a half-machine man, a cat (in a saucer), a person among fireflies | a robot, a cat in a collar, a plain man (no swarm) |
| A portrait, loaded | 5.5 s (median; 34 s the first, with Klein's load) | 9.7 s (median: ComfyUI started afresh, not the wording) |

What's learned: whatever comes first in the ask is what Klein paints, and saying a thing isn't in the picture names it. The first frame is kept and the round stops here. Left for the plan's tuning round: the ship in about a quarter of the portraits; crews that look one age and kind ("three old whalers": one old; most faces a brown-haired adult in their thirties); a crew that isn't people painted as a person. First thing to try then: the ask without the ship's description (the Crew line and the person's own line only), which is the only place the ring and the whale come from.

## 2026-12-26: A Crew line for a random ship (one round)

Russell: the Crew line was the one part of the sheet left blank on the ready-written ships and on a random one. The six ready-written ships have one written now, and the random ship's ask has a `crew` part. Measured on the same ten seeds, words only (`STRINGS_WORDS_ONLY=1 run_tests.py --llm test_live_random_ship`; `reports/random_ship/crew-before.md`, `crew-after.md`, `crew-after-2.md`):

| | Before (no crew part) | A crew part, with the whaler's as its example | Who's aboard rolled by code (kept) |
|---|---|---|---|
| Flags on the rest of the ship | 8 | 7 | 8 |
| Crew lines | none | 10, every one "Three [adjective] [people] who...": musicians 4, gardeners 3 | 10: clockmakers 4, bakers 2, cousins 2, a circus act, three generations of a family |
| A ship, once loaded | 2.5 s | 2.2 s | 4.2 s |

Left to itself the model copied the example's shape and fell back on the game's own subject (musicians) and gardens. So who's aboard is a fifth roll of code's (`RandomShip.CREWS`, twenty kinds, rolled last so a seed's other rolls stay as they were), and the model only says what they're like on this ship. The four clockmakers in ten are the dice's own repeat on these seeds, not the model's. The round stops here. The flags are the standing one (the description not beginning with the ship's name), as before. The time's rise is unexplained (the model was loaded afresh in that run): to watch.

## 2026-12-26: Each ship's take on the tunnel (one round on the asking)

The 9B chooses, from code's lists, how a ship's wormholes open, look and sound, from the sheet's Wormhole effect (`tunnel_take.gd`). Measured on twelve ships' words (the six starting ships and six written to be harder), `run_tests.py --llm test_live_tunnel_take`, reports in `reports/tunnel_take/`.

| | take-1 (first wording) | take-2 (kept) |
|---|---|---|
| Different takes of 12 | 12 | 12 |
| Answers of no use | 0 | 0 |
| An ask, on average | 0.9 s | 1.1 s |
| Openings | tear 4, fade 3, the other five once each | tear 4, fold 2, iris 2, pierce, spin, swallow, fade once each |
| The six starting ships' openings right | 6 of 6 | 6 of 6 |
| The Hive's box given flat sides | no (coils) | yes, 4 |
| A colour the words don't name | 4 (Whaler and Hive green, the needle red, the hoop gold) | 2 (Hive green, Pearl gold) |
| The hum rising, unasked | 7 of 12 | 7 of 12 |

The change between them: flat sides said to be for a box, a square, a corridor; and a last line that most words speak of only two or three of the choices. It got the Hive its box and halved the guessed colours, but flat sides then turned up where nothing called for them (the needle, the plain tug), and "fast" was guessed more. Kept as take-2; the round stops there. Left for the tuning round: gaps filled with guesses (a pace, fine streaks and a rising hum nearly every time, where "as it comes" was asked for), and "tears open" as the stand-by for words about no opening at all (a scream of sparks, moss, unzipping the sky: fair for the last).

**Five takes to choose between, for the yard's Wormhole stage** (Russell, 26 Dec). Three ways of asking were measured on the same ships (`reports/tunnel_take/take-3-five.md` to `take-8-five.md`):

| | One ask for five takes, told to keep what the words say (take-3) | The plain reading first, then one ask for five with its opening and colour held by the schema (take-4) | The same, with a line on each take (take-6) | The plain reading, then five small asks, each told what's been offered (take-7) | The plain reading, code's dice vary it into five, one ask for five lines (take-8, kept) |
|---|---|---|---|---|---|
| Takes of use and different | 20 of 20 | 20 of 20 | 5 of 25 | 10 of 25 | 25 of 25 |
| Takes keeping the opening the words call for | 3 of 15 | 15 of 15 | none usable | all that came | all, by the way they're made |
| Time a ship | 4.8 s | 5.5 s | 6.3 s | 6.7 s | 2.0 s |

What each taught: asked only in words to keep what the captain wrote, the model treats the opening as one more thing to vary (the whaler that "tears space" got one tear in five). Holding it in the schema fixed that, but five takes with a line each ran past the 512-token reply limit, and every answer was cut off. Five small asks fit, but the model gives the same take again however it's told what's been offered. So the model does what it's good at twice (reading the words into one take; writing five short lines) and code's dice do the varying (rule 3). The lines are what show the captain how a take answers their words (Russell, 26 Dec: "I can't see how what's typed relates"): for "A swirling pile of falling autumn leaves", "Autumn leaves whirl down in fast, tight spirals of burnt orange". The golden-rule review found the dice rolling over things the words do settle (a ship that "drifts slowly" given fast takes). So the plain reading now also says which of pace, twist, path, streaks and sound the words themselves speak of (`spoken_of`), and the dice leave those alone. On the twelve ships (`take-9.md`): pace for "a slow green burn" and "screams through", sound for "sings it open" and "humming lower and lower", none for seven of the twelve; nothing plainly wrong. Left: a line sometimes only lists the settings; the dice add an effect nothing asked for to about half the takes; a guess in the plain reading is in all five.

## 2026-12-24: The jump, timed against 60 seconds

`tools/jump_try.py` did one jump's making back to back on this PC's RTX 3080 Ti (12 GB): the system's text layers on `qwen3.5:9b` (sky, planets, extras, situation, parts of the theme, each told the ones before, then one picture prompt a thing), each planet's surface and each station or ship painted on FLUX.2 Klein 4B (ComfyUI, 384 px, 2 steps), and each station or ship made a rough shape on TripoSR. The prompts stand in for the game's, with answers of the size it will want: the time was measured, not the words. Records in `reports/jump_try/`.

| Run | The jump | Text | Pictures | Rough shapes |
|---|---|---|---|---|
| 4 planets, 2 ships, models loaded in turn (one heavy job at a time) | **97.5 s: over** | 36 s (18 s of it the 9B loading) | 58 s (27 s of it Klein loading; then 5 s each, Klein moved off the card after each) | 3 s |
| 7 planets, 2 ships, the 9B and Klein both kept on the card, TripoSR loaded beside them after the pictures (its load outside the jump) | **37.6 s: fits** | 22 s | 15 s (1.3 s each) | 2 s (all three on the card together) |
| 7 planets, the 4B kept on the card | (92 s, not a fair run: the 9B from the run before was still loaded, so the card overflowed; not run again, as the 9B already fits) | | | |

Outside the jump: the next system's theme (45 s of music) on ACE-Step 1.5 turbo, 48 s with loading, 20 s loaded; a ship made whole on TRELLIS.2, 45 s with loading; loading TripoSR 21 to 42 s, Klein 15 to 27 s, the 9B 12 to 20 s.

**What it means:** the making fits in 60 s even at the dice's most (7 planets), but only with the models kept loaded: the loads, not the asking, were what ran over. So the game loads the 9B, Klein and TripoSR once, in the yard before the first jump, and keeps them; the theme and the whole models (ACE-Step, TRELLIS.2) take turns on the card in the system, outside the jump. Not yet measured: the game's own drawing on the card beside them (these runs had no Godot window), and whether ACE-Step or TRELLIS.2 pushes the kept models off.

## 2026-12-24: Odd shapes from the words alone

`tools/shape_try.py` (then `tools/shape_sheet.py` for the sheet, four sides each, from a little above): five ships no block kit could make, each described as a player might, the 9B (`qwen3.5:9b`, the jump timing's `PICTURE_ASK` and `SHIP_FRAME`: front three-quarters at eye level, a flat background of one bright colour) writing the painter's prompt from the words alone; Klein 4B painting two seeds of each (ComfyUI, the game's switches, Klein moved off the card after each); TripoSR (WAISAD's shape server) shaping both; TRELLIS.2 making seed 1 whole. Pass mark: 4 of the 5 read as their shape from the front and the side.

| Ship | Pictures (2) | TripoSR rough (2) | TRELLIS.2 whole |
|---|---|---|---|
| A black cube covered in machinery | both a cube | both a cube | a cube, nearly black (the green glow lost); 84 s with its load |
| A silver sphere, a ring of windows | both spheres | both wrong: a helmet-like shell | a sphere, faceted, the band of windows kept; 41 s |
| A thin white needle, one blue engine | both needles | both wrong: a flat slab in the background's red (its cut-out lost) | a needle, the blue engine at the back; 16 s |
| A ring, four spokes to a hub | wheels (five spokes, not four) | both a wheel | a wheel, a strut through the hub; 22 s |
| A ship shaped like a whale | both whales | a whale (seed 1), a lumpy whale head (seed 2) | a whale, fins and tail; 16 s |

**Passed: 5 of 5 whole.** The 9B's prompts kept the player's words and added the frame (0.7 to 0.9 s each loaded, 20 s with its load). Klein: 5 s for each new prompt's first picture and 2.7 s for its second (31 s with its load), with Klein moved off the card each time; the jump timing's 1.3 s was with it kept loaded. TripoSR: under 2 s, but 2 of 5 wrong on thin and round shapes. TRELLIS.2: 16 to 41 s loaded, 84 s with its load; the shapes held from every side. Counts are only roughly kept (four spokes painted as five): fine for looks, and code never takes facts from a picture. Pictures and sheet in `reports/shape_try/odd-1/` (not in git).

## 2026-12-24: Odd shapes again, in the yard's own frame

The same five ships and seeds with `tools/shape_try.py --frame code`: the painter's prompt is the player's words exactly as written in code's frame (`scripts/ship/picture_prompt.gd`), and the 9B only picks the background colour from code's list of six (the yard's question since the blocks stage came out). Run because the first pass had the 9B write the whole prompt, so the frame round the raw words was untried.

| Ship | Background the 9B picked | Pictures (2) | TripoSR rough (2) | TRELLIS.2 whole |
|---|---|---|---|---|
| Black cube, glowing green | bright blue (not green: right) | both cubes | both cubes | a cube, dark; 106 s with its load |
| Silver sphere | bright green | both spheres | both wrong: mushroom shapes | a clean sphere with its band of windows (better than the first run's faceted one); 41 s |
| White needle, blue engine | bright green | needles, one with a wider body | lumpy, one a slab | a slim dart with the blue engine at the back; 20 s |
| Ring, four spokes | bright green | wheels (four spokes this time, one of them five) | both wheels | a wheel with its hub; 27 s |
| Whale | bright yellow | both whales | whales, lumpy | a whale, fins and tail; 21 s |

**Passed again: 5 of 5 whole**, so the yard's frame stands. The background question takes 0.2 s loaded (19 s with the 9B's load), against 0.7 to 0.9 s for writing a whole prompt; Klein 5.5 s for each new prompt's first picture, 2.8 to 3.1 s for its second (29 s with its load); TRELLIS.2 20 to 41 s loaded, 106 s with its load. TripoSR's rough shape failed on the sphere again (2 of 5 poor): the plan-details risk stands. Sheet in `reports/shape_try/odd-code-frame/` (not in git).

## 2026-12-24: Pictures on a dark plain background, cut out (one round)

The six ships to start from, seed 1, in the yard's frame with the bright background swapped for "plain dark grey" and for "plain black", cut out by BiRefNet in Klein's own ComfyUI job (an RGBA PNG; about 6 s a picture, as before). On dark grey Klein drew a shadow under every ship; on black, none. Every one cut cleanly on both, the Hive (black on black) included, its outline whole; the whaler's copper and green read truer than on yellow. Black kept: it's what TRELLIS.2 crops onto anyway, and the 9B's background question (a bright colour not on the ship) goes with it. Stopping point met in one round: the six cut cleanly.

## 2026-12-24: Painting the whole shape from more pictures, and facing it from the picture

Three tries at better colour on TRELLIS.2's shapes (try scripts outside the repo, odd-shapes set):
- **MV-Adapter** (SDXL painting six views fitted to the shape): too big. SDXL loaded at 8.2 GB, then spilled into ordinary memory painting and Windows stuttered; squeezing it would starve the other models (Russell: dropped).
- **One picture projected** onto the shape (about 3 s a ship): front corners only, and the picture's background bled in round the outline (an edge band ignored helped, not enough).
- **Four sides from Klein**, given the ship's picture as a reference (three separate views, or one 1536x384 turnaround sheet at about one picture's cost): Klein kept the look but often ignored the angle asked for; corners covered rose (whale 38% to 73% with the sheet), but every painted side brought its background in. TRELLIS.2's own colours (unlit base colour, no background) were the cleanest of all (Russell). Kept as they are; the background's taken out at the picture instead (cut out on a dark plain background, next).

Facing from the picture (the shape server's `/whole`, replacing the turn fitted to TripoSR's rough shape): TRELLIS.2's shape fitted to the picture's cut-out over turn and tilt, near-ties (within 0.03) settled by where its colourful corners land in the picture, a long ship's front three-quarters told from back by a perspective view. Plain colour matching got the needle wrong (a leftover green shadow in the cut counted as a match); matching only colourful landmarks to the nearest picture pixel of a like colour got both needle runs right (blue engine at the back, margin 0.89). The whale came out tail first by outline alone (and by the old rough-shape fit) until the perspective check: both runs then head first, checked from above. 0.7 to 3 s a ship. Cube and sphere have no nose to find; their turns are a guess either way.

## 2026-12-24: The Hive, whole, nothing like its picture

Russell's Hive (24 Dec): its rough shape (TripoSR) black with green, like the picture; its whole one (TRELLIS.2) "a crushed car". Its corner colours in the file: 0.008 on average (sRGB, 0-1), the rough's 0.096, no green at all. TRELLIS.2 run again on that picture straight in ComfyUI (WAISAD's recipe): 0.0008 in linear light, 0.010 as painted, no green, so it's TRELLIS.2's own answer, not the game's path; on the odd-shapes cube picture the same recipe kept green on 39% of its corners. So TRELLIS.2 loses a picture's small bright details on some pictures and not others, and its smoothed, cut-down surface reads crumpled; TripoSR's colours are the picture's own pixels. Which looks more like the picture, across ships, isn't measured: Russell settled it by taking TripoSR out of the yard (24 Dec).

## 2026-12-24: TRELLIS.2's baked textures against its corner colours (one round)

`tools/texture_try.py --label baked-1`: five odd ships (the whaler's picture was gone from the yard by then), each made whole both ways on the same picture: WAISAD's corners (PaintMesh) and baked (UnwrapMesh, BakeTextureFromVoxel at 1024 px from the dense mesh, ApplyTextureToMesh). Measured on 20,000 points spread evenly on the surface against the picture's own ship (0-1):

| Ship | Picture brightness / saturation | Corners | Baked | Baked's extra time |
|---|---|---|---|---|
| Cube | 0.12 / 0.44 | 0.08 / 0.92 | 0.10 / 0.78 | 13 s (its first) |
| Needle | 0.85 / 0.17 | 0.88 / 0.09 | 0.88 / 0.09 | 3 s |
| Ring | 0.37 / 0.22 | 0.29 / 0.07 | 0.29 / 0.07 | 5 s |
| Sphere | 0.78 / 0.14 | 0.91 / 0.08 | 0.90 / 0.08 | 4 s |
| Whale | 0.54 / 0.35 | 0.34 / 0.18 | 0.34 / 0.17 | 4 s |

**Baking barely changes the colours** (within 0.02 everywhere: both sample the same colour field), so it isn't the fix for dull colours; on the sheet it's finer only on the busy cube (its green glints sharper). The dullness is TRELLIS.2's colour being unlit: the picture's highlights and shine (the chrome sphere) aren't in it, so it comes out flatter and less saturated than the picture on every ship, and darker on the darker ones (the rough shape takes the picture's lit pixels, so looked livelier). The pass mark (closer on most, at 10 s or less) is met only by hundredths: not a real gain. Baked does bring metallic and roughness maps, which the corners can't carry (the sphere could shine), not judged here as the sheet's drawing ignores them. Sheet and shapes in `reports/texture_try/baked-1/` (not in git).

## 2026-12-24: TRELLIS.2 in the game

WAISAD's recipe (`tools/made/trellis_api.json`: 12 + 20 + 12 steps, remeshed and cut to 20,000 faces, painted on its corners) unchanged, in the painter's ComfyUI with its switches (`--reserve-vram 3.0`, `--disable-smart-memory`). The live test: Klein's picture of the black cube (seed 1, bright blue) made whole in 106.4 s with TRELLIS.2's first load, 19,091 faces; the odd-shapes test had 16 to 41 s loaded. In the game TRELLIS.2's models stay in ordinary memory after (`free_memory` false), so a second whole shape should load faster: measured when Russell tries it.

Russell's whaler (24 Dec): 19,956 faces; lengthways along x (3.8 times longer than wide), so the half turn left it sideways. Fitting each quarter turn to the rough shape (points on both surfaces, scaled to their longest side): its sides 0.243 and 0.247, its ends 0.198 and 0.203 (nose and tail 2% apart, the pointed bow forward, checked from above); the cube 0.1% apart. Its corner colours against the picture's ship (pixels kept by the cut, 0-1): brightness 0.23 against 0.41, saturation 0.26 against 0.43, green the strongest on 4% against 22%; the rough shape 0.35, 0.29, 13%.

## 2026-12-24: TripoSR in the game

WAISAD's shape server brought over (`tools/made/shape_server.py`, cut down to shape, rest and ready), on the card at half precision: ready in 18.6 s from cold, then about a second a shape (the whaler 1.0 s, 18,520 faces; the cube 0.8 s; the sphere 0.8 s, all cut out by the background's colour, none needing levelling), 16 MB left on the card resting. Through the game's own `triposr_shaper.gd` in the live test: 40.5 s with the server's start. Its shapes carry their colours on their corners and no material; Godot gives such a file a plain white material, so the game's loader now switches that material to show the corners' colours (the live test caught it).

Klein's shadow (24 Dec, Russell's first try): the frame says "no shadow", but Klein still drew a soft one under the hovering whaler, a deep orange on orange that drifts off the background's colour line as it darkens, so the shadow test missed it: left at up to 0.36 opaque, a faint patch TripoSR made into a solid disc. Measured on the four pictures of that try: cutting at 0.4 would drop 1.5 to 5% of the ships' own pixels, some inside the hull; instead a haze under 0.2 is dropped and any separate patch nowhere half opaque (`FAINTEST`, `SOLID`): the shadow gone, the ships losing 0.2 to 0.6%. The asking may yet do better (Klein drawing no shadow at all): left for the frame's tuning.

## 2026-12-24: The pictures' frame, so a ship's for space (two rounds)

Russell's whaler ("An old whaling ship, refitted for the stars…") came out a sea-going trawler on the water, though the frame began "A spaceship". `tools/frame_try.py` painted five ships on the yard's seeds 1 to 4 (the whaler; a galleon and a submarine "refitted" for space; the cube and the sphere, to catch a frame adding what wasn't written), each background fixed; sheets by `tools/frame_sheet.py` in `reports/frame_try/space-1` and `space-2`. 2.5 to 3 s a picture.

| Frame's start | Off the water | Whaler a spacecraft | Adds what wasn't written |
|---|---|---|---|
| "A spaceship," (before) | no: all sit on a surface | no | no |
| "A spaceship that flies in outer space, hovering in mid-air," | yes | a little | a stray starship on the cube, 3 of 4 |
| "A science-fiction spacecraft, built to fly between the stars and hovering in mid-air," | yes | mostly | a stray starship on the cube, 4 of 4 |
| "A spaceship hovering in mid-air," | yes | no: a trawler in the air | no |
| "A starship of the far future hovering in mid-air," | yes | mostly | a stray starship on the cube, 1 or 2 of 4 |
| "A spaceship, hovering in mid-air: one ship alone, whatever it looks like made for flying through space in the far future," | yes | a little | starships on the cube 4 of 4, wings on the sphere |

The galleon and submarine stay a galleon and a submarine in every frame, floating: what the player wrote. Words about space and the future pull Klein towards a stock starship, which it then adds beside an unusual shape. Stopped after two rounds for Russell's choice: **"A spaceship hovering in mid-air"** (24 Dec, "for now: we can tune these things later"), every ship off the water and nothing added.

## 2026-12-24: The 9B and Klein in the game, first live test

`tests/live/test_live_makers.gd` (`run_tests.py --llm`), through the game's own makers (`ollama_words.gd`, `comfy_painter.gd`): the 9B picked bright blue, not green, for the black cube that glows green; Klein painted the cube from the yard's frame, 42 s for the first picture with ComfyUI starting and Klein loading (the yard starts ComfyUI as it opens, so in play most of that's spent while the player writes). Both pass.

**Spilling into ordinary memory** (Russell, painting in the yard): with the 9B loaded (5.3 GB on the card) and ComfyUI keeping Klein and its encoder loaded beside it, the card was full (11.6 of 12.3 GB, ComfyUI 0.3 GB free) and 1.3 GB had spilled into ordinary memory (Windows' shared GPU memory), which slows everything on the card. Starting ComfyUI with `--disable-smart-memory` (Klein leaving the card after each picture) wasn't enough: restarted, the 9B's server still held 6.3 GB (0.9 GB of it spilled), ComfyUI 3.4 GB, and the first picture was still painting minutes after it started. The two don't fit together beside Godot and the desktop, so the 9B now lets the card go whenever the painter takes it (`makers.gd`'s `KEPT`: the painter and the rough shaper only); the background question took 7.4 s with the 9B loading. Measured in the game when Russell next plays.

## 2026-12-25: The captain's log entries (one round)

`tests/live/test_live_log.gd` (`run_tests.py --llm test_live_log`): five systems rolled by code (seeds 1 to 5) and worded by the 9B in every layer, a different stay played out in each by code (set tries, code's dice for how they went: put right and a resonance taken; one part back and left; passed through; a sour part and the resonance left behind; a few tries and left), then each entry asked exactly as the game asks (`captains_log.gd`: one ask, the concept's whaler as the ship, "dry, fond of the captain, and never impressed" as its voice). 1.1 to 1.8 s an ask (1.2 and 1.4 on average). As with the resonances, each run has the 9B word the systems afresh, so the two runs' asks aren't word for word the same. Records in `reports/log_live/live-1.md` (before) and `live-2.md` (after).

**The asking, before:** "\"I\" for yourself and \"the captain\" for the captain", and a stay left unfinished said as "1 of its 3 parts heard". **After:** "The captain is only ever \"the captain\" or \"they\": never \"he\" or \"she\", you don't know which", and "2 parts still lost".

| Measured on the five entries | Before (`live-1`) | After (`live-2`) |
|---|---|---|
| The captain called "he" (counted by hand before; a flag after) | 5 | 0 |
| The parts still lost got wrong ("leaving one part silent among three") | 1 | 0 |
| Left empty; not first person; a list or heading; over four sentences | 0 | 0 |
| Over its limit before code cut it (600 then; one of 708 letters) | 0 | 1 |
| Something told that isn't in the facts, read by hand | 2 small ("sing louder"; "his own resonance") | 5 small ("silence the low bass"; "their own resonance"; a shimmer that "returned to sleep"; power "low enough to keep us running"; "a fragment of melody" where no part came back) |

**What it means:** given code's facts as a list and told to have an opinion, the 9B writes a readable entry in the ship's voice, tells the tries in order without listing them, and adds no new happenings, though it muddles some of what it was given (the table's last row); unless told, it makes the captain a man. The limit's now 800 letters (the 708 one read well whole; cut at a sentence it lost its opinion). One round, and it stops. Left for the plan's round on the asking, if play shows them: the voice leaning on one phrase of the personality ("not impressed" in three of five after); the resonance left behind called the captain's own; small muddles of who did what.

## 2026-12-25: Resonances' three offers (one round)

`tests/live/test_live_resonance.gd` (`run_tests.py --llm test_live_resonance`): five systems rolled by code (seeds 1 to 5, each as jumped into) and worded by the 9B in every layer, then each one's three offers asked exactly as the game asks (`resonance.gd`: one ask, code's three pairs of ingredients, the concept's whaler as the ship). 1.3 to 2.2 s an ask. The two runs' asks aren't word for word the same: each run has the 9B word the systems afresh (seed 3's bass "lower strings" one run, "deep strings" the next), and code's "a ice world" became "an ice world" between them. Records in `reports/resonance_live/live-1.md` (before) and `live-2.md` (after).

**The asking, before:** the cost "written to follow the word \"but\" (begin with a small letter, not with \"but\")". **After:** "The game prints the two as \"<what>, but <cost>\", so write only the words after \"but\": begin with \"it\" or \"they\" (as in \"it only works in the dark\"...). A small, lasting nuisance in the ship's day-to-day working, never a death, a curse, or anything done to the captain."

| Measured on the fifteen offers | Before (`live-1`) | After (`live-2`) |
|---|---|---|
| The cost brings its own "but" or "yet" (read as "..., but but..."): counted by hand in `live-1.md`, whose own flags, narrower then, say 10 | 14 | 0 |
| A grand, permanent cost ("freezes the captain's own heart into stone forever") | 1 | 0 |
| An offer left empty (code's plain one stood in) | 0 | 0 |
| A gift or cost over its limit before code cut it | 1 | 0 |
| The keynote's words repeated; "the ship" in a gift | 0; 0 | 0; 1 |

**What it means:** told a clause "follows the word but", the 9B writes the word; shown how the two are printed, and given two costs to copy the shape of, it doesn't. Every offer used both its ingredients and none repeated the whaler's keynote, though nearly all lean on its brass pipes and its sad songs (its own words: rule 4 kept, perhaps too eagerly). One round, and it stops. Left for the plan's round on the asking, if they read badly in play: gifts that say what the ship does without saying what use it is ("it hums V's silence against the rock"); costs still heavier than a nuisance ("it eats all hope from crew dreams"); a gift beginning with a small letter or "They" for one thing.

## 2026-12-26: The crew's help with a trouble (first look, nothing changed)

`tests/live/test_live_crew_ideas.gd` (`run_tests.py --llm test_live_crew_ideas`): the six starting ships, each in a system of its own (seeds 11 to 16) worded as the game words it and with a crew made as the game asks; at the first place the trouble sends it, the crew's three ideas (`ideas.gd`), each judged as a try would be; then a plain try of the captain's ("Go in closer, carefully, and scan it") judged, rolled and told, and one of the crew's word on it. `reports/crew_ideas_live/ideas-1.md`. A first look to see the asks work on the 9B before Russell plays; no round on the asking (that's the plan's tuning round).

| Measured on the six ships (18 ideas, 6 words) | `ideas-1` |
|---|---|
| Ideas answers of no use; ideas missing | 0; 0 |
| Ideas over the 18 words asked | 5 (3 of them past 130 letters and cut mid-sentence: the cut's now 170, the ask unchanged) |
| Ideas or words beginning with the speaker's name | 0 |
| Ideas giving the ship something it hasn't (rule 4) | 0 (nearest: "my secret spice mix" in Pearl's core) |
| The judge on the crew's ideas | 7 good, 10 fair, 1 poor |
| The judge on the plain try | 0 good, 6 fair, 0 poor |
| An ideas ask; a word | 1.8 s; 0.6 s (the 9B loaded) |

**What it means:** both asks work first time and are quick. The three ideas at a place are told apart, mostly by code's approach ("asking it nicely" got a prayer, judged poor; "bold, all at once" got "seize the fractured resonance"), and the ones that use the ship's own nature are the ones judged good (the Whaler's navigator: "Sing that lost whale-song back through our pipes"). So the ideas do run better than a plain try, but not all good: the risk that the captain stops thinking is there to watch in play, not settled. Faults for the tuning round: a head's idea often comes from their rolled thing, or someone else's, more than their department (Pearl's head of science with a "secret spice mix", The Long Quiet's cook with "a stew of forgotten omens"); the word tends to retell the try, and once told the captain what they should have done ("Your scan missed the pipes; they could have sung back the lost part"), which is the teller's own fault leaking through (the telling it was given said the same). The teller's known faults show again here: "{The Long Quiet}" in braces, "this fair yet incomplete effort", "as the ship would say to you".

## 2026-12-25: The ship's crew and channel (first look, one round)

`tests/live/test_live_chatter.gd` (`run_tests.py --llm test_live_chatter`): the six starting ships each given a crew as the game asks (`crew.gd`), the last three with a Crew line written ("Six old whalers who never learned to whisper"; "My sister Odile flies her; the cook is a retired opera singer"; "A doctor who hates space and two cadets"), then two bursts each as the game asks (`chatter.gd`): one about a fact, one everyday. `reports/chatter_live/live-1.md` (before) and `live-2.md` (after).

**The asking, before:** a burst's answer was a list of plain strings, and the last messages were shown as "Name: words"; a crew card with a Crew line read "1. Grumpy; goes on about...". **After:** each message is `{from, says}` ("only the words they type (their name isn't part of it)"), the last messages shown as `- from Name: "words"`; a card reads "A head of department, who is grumpy and goes on about..."; names "never their job, rank or title... never a word for their manner"; and the Crew line "comes first. Anyone it names or describes is one of the three, with that name and as described".

| Measured on the six ships (12 bursts, 49 then 48 messages; 18 crew) | Before (`live-1`) | After (`live-2`) |
|---|---|---|
| Messages that begin with the speaker's name | 26 | 0 |
| Bursts garbled (a name where a message should be) | 1 | 0 |
| Crew named for a title or their manner ("Grumpy", "Chef Miller", "Officer Halloway") | 6 | 1 ("Gossip Glaze"), and a joke ("Barnacle Bill") |
| A written Crew line kept to: the sister Odile on the bridge / the opera-singer cook / the doctor who hates space | yes / yes / no | no / yes / no |
| A crew ask; a burst | 1.4 s once loaded (18.9 s the first); 1.2 s | 1.4 s; 1.7 s |

**What it means:** a slot of its own for who's speaking stops the model writing the name into the words; that was the whole of the first fault. The chat itself is quick and in character (Pearl answers in questions, The Long Quiet says little). The round didn't fix the Crew line, which matters most (rule 4): the people the captain wrote are fitted or lost by chance, Odile kept before and dropped after. One round, as planned. Left for the next (plan-details): ask for the captain's people first, in an ask of their own; crew who say "captain" for the ship, or take the credit for a try; the ship's AI narrating. Not measured: a long journey's repeats, the plain lines with no storyteller.

## 2026-12-25: The music model making a ship's hum from the Hum words (a try-out, then built)

The two sections below (the 9B choosing from six word lists) are how the hum was first made, kept as the record of why it changed: Russell's "A low bubble-popping pop-pop sound" came back as "low, warm, hollow, steady, breathing, clean". The 9B had kept "low"; code's hum, a drone steered by six lists, has nothing that can pop, so no wording of the ask could fix it. Their live test (`test_live_hum.gd`) is gone with that code.

`tools/hum_try.py` (not part of the game; ACE-Step's own Python): the game's music server asked for a one-part "theme" whose words are code's frame round the captain's own ("Spaceship engine hum, one continuous steady drone, ambient sound design, sound effect, no melody, no drums, no beat, no song. The hum: ..."), 32 steps, 60 bpm, C minor. Sounds and reports in `reports/hum_try/`.

| Run | What | Result |
|---|---|---|
| `try-1` | 11 hums of 12 s from four Hum phrases (five seeds of the bubble one) | 7 s each once loaded (59 s the first, 50 of it loading). By the numbers the five of one phrase differ widely. Russell listened to all eleven: "those sound pretty good" |
| `loop-1`, `len-16` | Three of them at 16 s | Two of the three (bubble seed 1, groan seed 1) came out as a pulse on the beat: loud for half a second, silent for half, all the way through. The last 2 s of every one silent |
| `len-12-loop` | The same three at 12 s, last 2 s blended into the first 2 | None pulsing (the same two seeds steady, as in `try-1`). The join quiet: 0.29, 0.04 and 0.16 of the whole's loudness, because the model fades in at the start and dies away at the end |
| `len-12-loop-2` | The same, the first 0.5 s and last 1 s cut off, then 1.5 s blended (what the game asks) | 9 s loops; the join at 0.90 and 1.13 of the whole's loudness on the two steady ones, the step across it 2 to 3% of the sound's biggest |

**What it means:** the music model makes hums that fit words code's lists couldn't hold, in about 7 seconds each, so five to choose between cost about half a minute. The length matters: 16 s (four bars at 60 bpm) pulled two of three into a beat, 12 s didn't, on three seeds only. One seed (bubble 2) is bursts with silence between at either length; in the yard it's one of five to pass over. Not measured: how the 9 s loop sounds as it comes round, how a hum sits under a system's music, hums from a description alone (no Hum words). Russell played the first build, which asked for 16 s and looped 14: "hums work"; the 12 s version built after is his to hear (the plan's "For Russell to try").

## 2026-12-25: Each ship's own hum: six words from code's lists (first look, no round needed)

*Superseded the same day by the music model (above); the code and its live test are gone.*

`tests/live/test_live_hum.gd` (`run_tests.py --llm test_live_hum`): the yard's six starting ships asked for their hum exactly as the game asks (`hum_maker.gd`: one ask, a word from each of six lists, the schema's enums holding it to them), each twice: with its Hum words and from its description alone. 0.6 to 0.9 s an ask. Record: `reports/hum_live/live-1.md`.

| Measured on the twelve hums | `live-1` |
|---|---|
| An answer off code's lists (no hum made) | 0 |
| The same six choices as another ship | 0 |
| With Hum words, the choices follow them, read by hand | 6 of 6 ("A pure high note, like a finger round a wet glass": high, clear, pure, steady, even, clean; "Low, with a groan in it": low, dark, hollow, restless, heaving, breathy) |
| From the description alone: dark / low or very low | 5 of 6 / 6 of 6 |

**What it means:** asked to choose words, not numbers, the 9B does it quickly and stays on the lists, and a captain's own words about the hum steer it. Left alone with a description it reaches for low and dark, so ships without Hum words will sound more alike than those with; "Different ships should get different hums" in the asking doesn't stop that. Nothing reworded. Not measured: how the hums sound, which is Russell's to hear in the game.

## 2026-12-25: Five takes on a ship's hum, for the yard (one round)

*Superseded the same day by the music model (above); the code and its live test are gone.*

Russell (25 Dec): the yard's Hum stage should offer five variants of the hum written on the ship, as the pictures are. One ask for all five (`HumMaker.takes_question`: the same lists, an array of exactly five). `test_live_hum.gd`'s second test: the six starting ships, with their Hum words and without; `reports/hum_live/live-2-takes.md` (before) and `live-3-takes.md` (after).

**The asking, before:** "Every take must fit what the captain says about the hum itself... no two takes may be the same: where the captain's words leave something open, try a different word in each take." **After:** "5 versions of the same hum, not 5 different hums... First decide which of the six things the captain's words settle (\"deep\" settles the pitch as low or very low; \"pure\" settles the body; \"slow\" settles the motion): those keep to what the captain said in every take. Then make the takes differ only in the things the captain's words leave open, one or two of them changed from take to take."

| Measured on the six ships with Hum words (30 takes) | Before (`live-2`) | After (`live-3`) |
|---|---|---|
| Takes kept (on the lists, not the same as another) | 28 of 30 | 29 of 30 |
| "Deep, slow whale-song": takes low or very low / slow-beating or steady | 4 of 5 / 3 of 5 | 5 of 5 / 4 of 5 |
| "A pure high note...": takes pure / high | 3 of 5 / 3 of 5 | 5 of 5 / 3 of 5 |
| "A thin whistle, almost too high to hear": takes high | 2 of 3 | 4 of 4 |
| "Low, with a groan in it": takes low or very low | 4 of 5 | 4 of 5 |
| An ask | 3.1 s on average | 3.1 s on average |

**What it means:** five takes in one ask come back whole and on the lists nearly every time, in about 3 seconds. Asked only to differ, the 9B varied everything, the captain's words with it; told to settle first what the words fix, it mostly holds them (the whistle always high, the pure note always pure) and varies the rest, but a "middle" still turns up under "low" and "high". One round, as planned; whether what's left matters is for Russell's ear. Ships with no Hum words get five widely different hums both before and after, which suits them. A set can come one short (a repeat dropped): the stage offers four.

## 2026-12-25: Resonances that stand on their own: a name, what it is and does, its drawback (a second round, from play)

Russell's first play (25 Dec): every offer read "it hums through clogged pipes..., but it vibrates loose bolts": out of context there's no telling what "it" is. The asking had said "No name for it". Same test, same five seeds, `reports/resonance_live/live-2.md` (before) and `live-3.md` (after); as before, each run has the 9B word the systems afresh.

**The asking, before:** "\"what\": what now rings in the ship: one thing it can do or sense... No name for it, no \"the ship\"." **After:** a "name" ("two to four words, like the title on a card"), and "what" as "what it is and what it does... Begin with the thing itself, a noun (\"A red glow in the hull plates that warms frozen ground\"): never with \"it\"". The game prints "<name>: <what>, but <cost>".

| Measured on the fifteen offers | Before (`live-2`) | After (`live-3`) |
|---|---|---|
| A gift that names no thing: begins "it" or "they" / with a bare verb ("Thaws...", "humming...") | 9 / 6 | 0 / 0 |
| Has a name | 0 (not asked) | 15 |
| The cost brings its own "but"; a grand cost; left empty | 0; 0; 0 | 0; 0; 0 |
| Over its limit before code cut it; the keynote's words repeated | 0; 0 | 1 (a gift of 117 letters); 1 ("whale-song") |
| "The ship" in a gift | 1 | 0 |
| An ask | 1.3 to 1.6 s (1.5 on average) | 2.3 s on average |

**What it means:** asked for a name and a noun, it gives both every time ("Obsidian Bellows: Black stone vents that exhale cold wind to cool overheated oceans, but they freeze breath on lips if the crew speaks too loudly"). Left, for the plan's round on the asking if play shows them: a few describe the system's music or a place in it, not a thing aboard ("Soft felt brushes tap irregularly on a large cymbal..."; "A station of light in the void..."); a cost that reaches back into the system's story ("it forces the keeper to listen"); costs running longer than a small nuisance.

## 2026-12-25: The music model spilling off the card, and its offload switch

In Russell's first play with the music (25 Dec) the home system's theme never came: asked at 13:09:47, cut off unfinished 191 s later when the game closed. Measured while it ran: the card at 11.65 of 12 GB and 100% busy, the music server holding 9.3 GB of it and 0.3 GB spilled into system memory; the desktop, the browser, the editor and the game's own window had the rest. Spilled, the model crawls.

One theme (that system's own ask, seed 79271) made by the server alone, the card at 1.8 GB before it started, cold then warm:

| The server started | Card at its peak, cold / warm | The theme, cold / warm | A part, warm |
|---|---|---|---|
| As it was (the whole model on the card) | 11.5 / 11.1 GB | 51 s / 20 s | 5.3 to 6.4 s |
| With `--offload` (ACE-Step's `offload_to_cpu`: only the piece in use on the card) | 9.7 / 10.1 GB | 43 s / 26 s | 7.9 to 8.0 s |

**What it means:** as it was, a theme needed about 9.7 GB above what the desktop already used: no room for the game beside it on 12 GB. With the switch it needs about 8.3 GB, 1.4 GB less, for 6 s more a theme. The game now starts its server with it. Not measured: a theme made with the game's window open and the switch on (the next play shows it: the badge now times each job); ACE-Step's other switches (`offload_dit_to_cpu`, quantization) are untried, and are what to reach for if it still spills.

## 2026-12-25: Themes in the game: the composer timed, and what plays each part (one round)

`tests/live/test_live_theme.gd` (`run_tests.py --llm test_live_theme`): five systems rolled by code (seeds 1 to 5: eerie, stately, lonely, restless, tense), each one's star and theme layers worded by the 9B and its theme made by ACE-Step 1.5's base model, through the game's own makers, so the card changes hands for real. Records and the sounds in `reports/theme_live/live-1/` (before) and `live-2/` (after).

**The timing** (the same in both runs): a theme about 21.5 s from asking to three files, 5.2 s of it the model's load and 4.6 to 5.1 s a part (36 s for a run's first, its load 15 s; 53 s the very first time, read from the disk). The 9B's two layers 6.2 to 7 s once loaded. The music model holds about 7.5 GB of the card while it works and lets it go after (9 MB left). No part came out all but empty, 30 of 30; every part 45 s and readable.

**The asking, before:** "middle: the lead melody: one instrument... Say its kind in melody_kind, from the list." **After:** each answer "only an instrument and how it's played... with no label in front"; the bass "a deep, low-pitched instrument that can carry a bass line (a double bass, a tuba, a low organ, a bass synth...)"; the melody's family asked first, each family explained by its instruments, then the instrument "of that family" (the schema's order changed to match, and its field named `melody`).

| Measured on the five | Before (`live-1`) | After (`live-2`) |
|---|---|---|
| The melody's words begin with a label ("melody_kind: 'glass_flute' played...") | 5 | 0 |
| The melody's kind fits its instrument | 1 (an oboe as strings, a harmonica as brass, a harp's the only fit) | 5 |
| The bass line is given a low instrument | 3 (tuned glass bowls; a glass harmonica) | 4 (seed 4: "rusted metal cylinder scraped with a wire loop") |

**What it means:** the 9B copied the field's name into its answer when two fields were described in one line, and guessed a family from a bare list; a field a line, explained, and asked in the order it's needed fixed both. One round, as planned, and it stops: the restless system's scraped cylinder is left as it is (odd instruments are wanted; whether it carries a bass line is for Russell's ears). Not measured: whether the themes are told apart (the fingerprints of `theme_try.py`), and what they sound like, which is Russell's listen.

## 2026-12-24: Themes on ACE-Step 1.5, told apart and split

`tools/theme_try.py` made five 45-second themes on ACE-Step 1.5 turbo (ComfyUI's template: 8 steps, the 0.6B and 1.7B text encoders, instrumental), from five stars and moods worded by hand (red dwarf, mournful; blue giant, triumphant; yellow star, hopeful; pulsar, tense; white dwarf, eerie). 45 s for the first with its load, then 19 to 20 s each. Each was split into low, middle and high parts by filters (200 Hz and 2 kHz) and by Demucs stems (htdemucs: bass, the rest, drums; 1.1 s a theme on the card). Records and the sounds in `reports/theme_try/night-1/`.

- **Told apart:** each theme's fingerprint (loudness in 24 bands, how much it moves, the 12 notes' share) is further from every other theme's (0.134 to 0.405) than from its own other half (at most 0.123). The closest pair, the blue giant and the pulsar (0.134), are both fast and driving: words that differ in speed and instruments, not only mood, keep themes apart.
- **What a part carries** (averaged over the five; harmony and rhythm are the part against the whole theme, 1 the same):

| Split | Part | Energy | Harmony | Rhythm |
|---|---|---|---|---|
| Filters | low / middle / high | 0.59 / 0.36 / 0.02 | 0.91 / 0.78 / 0.44 | 0.75 / 0.83 / 0.82 |
| Stems | low / middle / high | 0.14 / 0.47 / 0.36 | 0.82 / 0.78 / 0.88 | 0.35 / 0.67 / 0.83 |

Every part matched its own theme better than the other four, by either split; but a part is cut from its own theme in step with it, so that's expected, and weak evidence. The useful difference is the energy: filters leave a high part that's barely there, stems share the theme out. **What it means:** stems lead for the puzzle; Russell's ears decide whether a part sounds like its theme coming back.

**Russell's listen (25 Dec, the try-out pages):** the five sound good, but the averages hid that some stems are nearly empty: a theme with no bass or drums has no low or high part (each stem's loudness, root mean square: the hopeful theme low 0.002, middle 0.082, high 0.001; the eerie one low 0.001; the mournful one high 0.005; only the blue giant and the pulsar carry three). A collected part must make a difference you can hear, so the measure that counts is each theme's quietest part. Next: the asking names three layers in every theme, measured on the same five seeds.

## 2026-12-25: Themes asked for three layers (one round)

**Changed:** each theme's description (`tools/theme_try.py`, `LAYERS`, `--layers`) named three layers in its own mood, one for each part Demucs splits out: a bass line (cello and double bass; bass guitar and low brass; upright bass; synth bass; sub bass), a lead melody, and percussion (frame drum and brushes; snare and timpani; hand percussion; electronic drums; soft ticking). The same five seeds (7 to 11), bpm and keys. **Measured:** each theme's quietest stem, as its share of the theme's energy (pass: 15% in every theme). Records in `reports/theme_try/night-1/` (before, remeasured) and `layers-1/` (after).

| Theme | Before: quietest stem | After: low / middle / high | After: quietest |
|---|---|---|---|
| 0, red dwarf | 0.8% (high) | 49 / 8 / 2% | 2.4% (high) |
| 1, blue giant | 8.5% (low) | 27 / 38 / 31% | 26.6% (low) |
| 2, yellow, hopeful | 0.0% (high) | 3 / 40 / 53% | 3.2% (low) |
| 3, pulsar | 2.2% (middle) | 26 / 4 / 64% | 3.9% (middle) |
| 4, white dwarf | 0.0% (low) | 23 / 15 / 54% | 14.7% (middle) |

**What it means:** naming the layers moved every theme's quietest part up, and brought the empty bass and drums in where they'd been missing, but in four themes a different part went quiet instead (the hopeful theme's bass, the pulsar's melody): the model balances the mix its own way. Only the blue giant passes. The themes also came out more alike (closest pair 0.077, from 0.134; the hopeful theme and the pulsar now nearest), likely the shared "three clear layers" words. One round, as planned: it fails by the numbers; Russell's ears next (energy undercounts the high parts), then whether the parts are made apart.

## 2026-12-25: All five test themes made a part at a time

`tools/layer_try.py`, the five stars and moods (theme_try's tempos and keys, seeds from 7), each a bass line from words then percussion and a melody by lego, the melody's instrument in the theme's mood (strings, brass, flute, synth, music box); 32 steps, the base model. Records in `reports/theme_try/lego-5/`.

- **Time:** the base model loaded in 6.6 s; a part took 4.7 to 13.4 s (7.1 s on average), so a theme 15 to 28 s.
- **Every lego part came back alone** (none of what it was given in its answer, 10 of 10).
- **Told apart, only just:** the closest pair (the blue giant and the pulsar, both fast and driving, again) 0.068 apart, against a theme's own halves' 0.063. Closer than the split themes were (0.134): the bass-first making seems to pull them together. Russell listened: "they all work well".
- **Levels as they came:** the quietest part ran from 5.9% (the pulsar's drums) to 32.9%; as separate tracks the game sets each part's level, so this is not a fault.

## 2026-12-25: A theme made a layer at a time (ACE-Step 1.5 base, lego)

**Tried:** ACE-Step 1.5's own code and base model (`acestep-v15-base`, not the turbo ComfyUI runs), `tools/layer_try.py`: the hopeful yellow star's theme (95 bpm, G major, 45 s, seed 9) as a bass line from words ("solo upright bass line only..."), then lego's "Generate the percussion track based on the audio context:" onto it, then the woodwinds (a flute melody) onto both; 32 steps, guidance 7, the language model off. Records in `reports/theme_try/lego-1/`.

| Part | Made by | Time | Source in the answer | Share of the theme | Where its sound sits |
|---|---|---|---|---|---|
| low | words alone (bass) | 5.5 s | - | 41% | 91% below 250 Hz |
| high | lego (percussion) | 5.3 s | 0.00 | 13.5% | spread: 40% low, 52% middle |
| middle | lego (woodwinds) | 5.6 s | 0.00 | 45% | 91% from 250 Hz to 2 kHz |

**What it means:** lego hands back only the new track, so every part is its own track and the game, not the model, sets how loud each is: a part can't be lost in the mix. The base model is quick on this card (8 s to load, under 6 s a layer, against turbo's 20 s a theme in ComfyUI). Not yet known: whether the three are in time and in key together (lego is meant to follow its context; Russell's ears), and the base model's room on the card beside the kept models.

## 2026-12-24: The situation, in text, first look

`tools/situation_try.py`: code rolls a system (star, an odd ingredient, which part of the theme is lost) and keeps the facts (steps back, trouble, tries); `qwen3.5:9b` sets the scene, judges each attempt good, fair or poor (temperature 0.2), and tells what happened, held to code's roll (temperature 0.7); three good steps bring the part back, six tries at most. Played three times with the 9B as the player (temperature 0.9), the yard's example ship. Transcripts in `reports/situation_try/night-1/`. No change measured yet: this is the "before".

- **Judged:** 7 good, 3 fair, 0 poor in 10 attempts (a small sample: enough to see a lean, not to measure one); the same attempt twice in a row was judged good both times. Leans "good", as the plan feared (the 9B as the player writes fair ideas, but not that fair).
- **The teller broke rule 4** once: the ship's words say "an engineer who talks to the engines"; after a cost, the teller had him unable to talk to the machinery for good. Costs it told were permanent and grew (a cracked pipe, a lost voice, then another), though code only said "at a cost".
- **The telling:** echoes the attempt word for word as its first sentence; once repeated the previous telling whole; says "the dice say it works" and "2 of 3 steps now" (the asking gave it those words); drifts between I, you and we; opened the wormhole before the part was back.

Russell played it once in the try-out pages (25 Dec): "quite interesting"; his three tries were judged good, fair, fair. **What it means** (fixed in the asking, measured before and after, when situations come into the game): the judge needs examples of each mark and the repeat to count against; the cost needs to be code's (what it hits, rolled from the sheet, and how long it lasts), told rather than invented; the teller must not be handed the bookkeeping's words.

## 2026-12-25: A system in words (one round)

The game's own questions (`scripts/galaxy/system_words.gd`), asked by the live test `tests/live/test_live_system_words.gd` on five seeded home systems (3, 11, 23, 37, 41) on `qwen3.5:9b`: four layers, each told the ones before (the star, the sky, the planets in one list, the extras), the facts all code's (class, mood, each planet's kind and life, which earn a name, the extras), the model giving only names and looks. Reports in `reports/system_words/` (round0-before, round1-after; local only, as `reports/` isn't committed); the test flags a word for something code didn't roll (a moon, a nebula, life where there's none).

| Round | Real contradictions | Flags | Asking, all five | Names |
|---|---|---|---|---|
| Before | 0 | 2 (both "devoid of life": the checker's mistake) | 44 s (19 s of it the 9B loading; then 4 to 5 s a system) | Two stars called Cinder, two planets Hollow; rust and ember in every system |
| After | 0 | 3 (all "void of life" and the like: the checker, since fixed) | 30.5 s (6 s loading; 4 to 6 s a system) | Five different stars (Logan, Summur, Emon, Velora, Sumar) |

- **Before:** every place had words and nothing code hadn't rolled was added. But names repeated across seeds; the star was seen "low in the sky" over "cold ground" (the player is in space); one sky repeated its star word for word; an unnamed planet was called "Shiver-Deep" in its look; every line of a long list began "From orbit", and the mood's own word came six times in one system.
- **Changed:** code rolls the sound each name begins with (`galaxy.gd` SOUNDS: better dice, not a rule that corrects the model); the system prompt says everything is seen from a passing ship, not to say the mood's word, repeat what's been said, restate a kind or start "From orbit"; the sky is told the star's been described; each unnamed planet's line gives its numbered name.
- **After:** the names, the viewpoint, the sky and the leaked name were fixed. Still there: a long list (seed 41, six planets) restates each kind and its lack of life flatly ("an ice world stripped of life"); "Logan" is an everyday name; two stars rolled the same sound ("Su") and sound alike. **Worse:** the extras' looks shrank to fragments ("a station near Sumar V"), the "who made it" lost.
- **Read as one place:** both rounds judged by Claude reading the five reports whole (not blind): each system holds together (its star's colour carried into its planets, the mood kept), seed 41's flat list the weakest. Russell's read comes from playing it.
- **What it means:** the round stops here, as agreed. The extras' looks are fixed when the other places are painted (in the plan's Later), where the painter needs a real description of each station (an extra asked on its own, as each picture will be); the long list, if it reads flat in play, splits into a question a planet.

## 2026-12-25: Planets, painted or drawn (a try-out sheet)

A scratch script painted three whole-planet maps on Klein (768 x 384, the yard's 2 steps, no cut-out) from code's frame ("a flat texture map of the whole surface of a {kind}, the globe unwrapped … as an equirectangular world map … no space, no stars, no planet edge"), wrapped them once on a sphere and lit them in numpy (the star's light, a soft day/night edge, an atmosphere rim, noise clouds on the earth-like one), beside the same kinds drawn by a shader alone, and a giant's bands. 5 s a map once Klein was loaded (28 s with its load). Painted and wrapped looked most like planets (the rocky one a Mars, the ice one cracked all over, every side different, no seam once the map's edges were blended); shader-only looked cartoon-like, except a giant's bands, which looked right. **Klein painted Earth itself** for "an ocean world … continents" asked as a world map (Africa, Australia, a map's border lines): the frame must ask for an alien world. Russell picked painted rocky worlds and shader giants.

## 2026-12-25: Planets' maps, from the 9B's words (one round)

The game's maps layer (`system_words.gd`: for each rocky world the 9B describes its surface, which code puts in `MAP_FRAME` for Klein, 768 x 384, not cut out; for each giant it picks three band colours from code's palette), asked and painted by `tests/live/test_live_system_words.gd` on the same five seeds, every map laid out on a sheet (`reports/system_words/maps-round0/sheet.png`, `maps-round1/`, local only). 14 maps a round: 31 s for the first with Klein's load, then 5.4 to 5.6 s each.

| Round | Flat maps | A planet floating on a background | Earth's continents |
|---|---|---|---|
| Before | 6 of 14 | 8 (one as a diamond) | 1 (seed 3) |
| After | 14 of 14 | 0 | 1 (seed 3, still) |

- **Before:** the 9B described each planet whole ("a silent marble of white ice", "a fractured sphere", "a stark diamond"), and Klein painted exactly that, a globe on a background, whatever the frame said. The maps whose words were only ground (dunes, cracked ice, craters) came out flat.
- **Changed:** the 9B is told to describe only the ground, never the planet itself (its shape, how it looks from space, its light); the frame leads with "a flat top-down terrain texture filling the whole frame edge to edge" and ends "only the ground: no planet, no sphere".
- **After:** every map flat. Still there: seed 3's earth-like world keeps Earth's continents (its words, "continents meet teeming life", say no more than that); the giants' colours are mostly cream, white and grey, and seldom palest first. Some maps read strange but follow their words (an ocean world of blue storms on "deep orange fire").
- **What it means:** the round stops here. An earth-like world's words need their own shapes of land (code could roll how much is sea and how the land lies, so the 9B describes those); the giants' colours could come from code's dice by kind, the 9B only choosing among them. Both if they look wrong in play.

## 2026-12-25: Each extra asked on its own (one round)

The same five seeds (3, 11, 23, 37, 41), the 9B on Ollama; before is `reports/system_words/round1-after.md`, after `extras-round0.md`. Code also rolls from sixteen kinds of extra now, so the kinds differ between the two (the same seeds give a ship, an obelisk and a station before; a wreck, a station and a solar sail after).

| Round | Extras with a full look | Seen from space | Asking per extra |
|---|---|---|---|
| Before (all in one question) | 0 of 3 | 2 of 3 | about 1.2 s (the whole layer) |
| After (one question each) | 3 of 3 | 3 of 3 | about 1.0 s |

- **Before:** the extras came back as fragments, "Lemur: a station near Sumar V", and an obelisk "rising from Tithra's frozen crust", on the ground.
- **Changed:** one question per extra, told everything written so far, asking for a name and two or three sentences on its shape, size, colours, lights and who made it, from a ship close by.
- **After:** every extra a full look, from space ("a shattered husk of dull grey metal floats just outside the haze of Logan I, its hull torn open…"). One flag in the round, on a planet in a system with no extras ("Emon IV (no life) says 'living'"), not from this change.
- **What it means:** the round stops here; the looks are good enough to paint from, which is the next job.

## 2026-12-25: Here pictures, painted from the looks (one round)

The same five seeds; Klein paints every place but a rocky world (29 pictures: 5 stars, 6 giants, 3 extras, 15 wormholes), its prompt code's frame for its kind round the look the 9B already wrote (no further question to the 9B). Sheets: `reports/system_words/pictures-round0/pictures.png` before, `pictures-round1/pictures.png` after. About 3.3 s a picture once Klein's loaded.

| Round | Stars painted as suns | Pictures with a ship in front |
|---|---|---|
| Before | 3 of 5 (two five-pointed stars) | about 9 of 29 |
| After | 5 of 5 | 0 of 29 |

- **Before:** the frame said "a orange star … seen whole from a passing ship". Klein drew the word "star" as a five-pointed star, and drew the passing ship: a ship's bow at the foot of the picture.
- **Changed:** a star is "a sun, a huge sphere of glowing plasma"; the frame says "seen whole in space, alone and centred, nothing in the foreground", and no signature.
- **After:** every star a glowing sphere in its class's colour, giants banded (a ringed one with its ring), the wreck, the station and the solar sail each as their words say. A system's wormholes look alike (one prompt from code's facts; the game gives each its own seed).
- **What it means:** the round stops here. Giants' pictures don't always show the bands their words picked (cream and grey mostly); fine unless it shows in play.

## 2026-12-26: How a ship bobs along: four dials from its words (measured once, kept)

The Movement stage's one ask (`ShipMoves.bob_question`, "ship bob"): the ship's name, description and manner, and four dials to set, 0 to 10 each (Hover, Quickness, Lean, Sway), each with what its ends mean. `run_tests.py --llm test_live_ship_bob`, twelve ships (the six ready-written, six more). Record: `reports/ship_bob/bob-1.md`.

| | Usable answers | Different settings | Hover | Quickness | Lean | Sway | An ask |
|---|---|---|---|---|---|---|---|
| bob-1 | 12 of 12 | 12 of 12 | 0 to 8 | 1 to 10 | 2 to 9 | 0 to 9 | 0.5 s |

- **Reads well:** Anvil 0, 1, 2, 0; Shriek 2, 10, 9, 4; Old Mother 6, 2, 8, 9; The Eel 2, 7, 8, 9; Number Nine 2, 4, 3, 1.
- **Left for the tuning round:** Sway given to ships that aren't alive (The Hive 7, The Patient Whaler 6, Halo Wanderer 5, Mossback 5); Lean is 8 on seven of the twelve.
- **What it means:** kept as it is. The player drags from there, so a start that's roughly right is enough.

## 2026-12-26: The crew's portraits without the ship's description (measured, kept)

Russell's first look at real portraits: "all the portraits have the ship behind them: just need their plain portrait". The frame's last sentence, the ship's description, is taken out (the entry below named it as the first thing to try: the only place the ring and the whale come from), and so is "no spaceship in the picture" (saying a thing isn't there names it). What's left: the person, their department and line, the Crew line, and "on a plain dark background, nothing behind them". **Measured** on the same 21 portraits and seeds as portraits-2 (`reports/portraits/portraits-3.png`): 21 of 21 painted, about 5.2 s each, and the ship is in none of them (6 of 21 before). The cat and the robot are still a cat and a robot. Still there, for the tuning round: crews of one age and kind (one old man among "three old whalers"; nearly every face dark-haired and thirty-odd), a line's detail painted literally (Orrin, who "reads the green glow", has a green-lit face), and the swarm of fireflies painted as a person with sparks round them.

## 2026-12-26: The engines' colour and style, chosen first (measured once, kept)

The Engines stage's ask (`ShipMoves.engines_question`, "ship engines"): the ship's name, description and manner; a colour from code's ten (nine and "none") and a style from code's seven, by schema. Twelve ships. Record: `reports/ship_bob/engines-1-engines.md`.

- **12 of 12 usable, 0.5 s an ask.** Colours: amber 5, green 2, violet 2, gold, blue, red. Styles: plume 4, halo 4, beam 2, rings 2.
- **Reads well:** The Long Quiet ("one blue engine") blue, beam; The Hive ("glowing green") green, rings; Pearl gold, halo; Anvil red, plume.
- **Left for the tuning round:** amber is the fallback (5 of 12); "none" never chosen, even for Old Mother, who swims; twin, triple and sparks never chosen.

## 2026-12-26: The look, chosen first (one round on the asking, four wordings, stopped)

The Look stage's ask (`ShipLooks.question`, "ship look"): the ship's name and description; dials 0 to 10, what the wear is, the glow's colour by name, and three lights true or false. The same twelve ships each time. Records: `reports/ship_bob/look-1-look.md` to `look-4-look.md`.

| | What was asked | What it gave |
|---|---|---|
| look-1 | All seven dials; "5 is as painted" on brightness, colour and tint | 11 of 12 moved those three off the middle: Colour 0 on The Hive, Number Nine and Anvil (greyed), Brightness 2 on Old Mother and Upfall. Pearl's enamel Metal 10. Shine 3 on 11 of 12. Running lights on 9 of 12. |
| look-2 | Brightness, colour and tint not asked (left as painted for the player); each dial's ends spelled out; lights false unless the words speak of them | Pearl Shine 7, Metal 0. But Wear 5 on 8 of 12 (the "5 old and used" in the ask), Number Nine Wear 10. Running lights on 6. |
| look-3 | Wear and Metal as "0 unless the words say… then…" | Wear 0 on the clean ships. But Metal 6 on 7 of 12 (the "then 6 to 10"), Old Mother among them. Running lights on 10. |
| look-4 (kept) | Wear from look-3, Metal from look-2 | Pearl 7, 0, 0, 0. The Hive Glow 10, green. Old Mother Wear 10 moss, Glow 8. Clean ships Wear 0 to 3. Lights: none on 6, running on 5. |

- **All four: 12 of 12 usable, about 1.1 s an ask.**
- **What it means:** the smaller question is the fix that held: the ship's colours are the painter's, so the model isn't asked about them. A number named in the ask ("5 old and used", "6 to 10") becomes the answer for most ships.
- **Left for the tuning round** (it stops here): Wear overdone on some (Shriek 10 with soot, The Eel 7, Old Mother 10); bare metal missed (Anvil's iron 3, the Whaler's copper 3); a stray Glow 1; lights guessed, not read (Old Mother running lights and a searchlight); the glow's colour chosen even where nothing glows (harmless: unseen at Glow 0).

<!-- Template for an entry:

## 2026-12-26: An uncharted system's asks (changed, not yet measured)

For a system found through a Resonance wormhole the star and extras asks tell the storyteller to give no name (the star: "It's uncharted: give it no name, and call it only \"the star\""), with `name` out of their schemas; the resonance ask there asks for five offers, not three (and says "They must all be plainly different" where it said "The three"); every other ask is as it was. Not measured live: no found system has been played yet. To check in the tuning round, on the same seeds charted and uncharted: whether the looks still read well with nothing to call the star, and whether a name slips into a look anyway.

## 2026-12-26: The 9B invents troubles (one round on the asking, measured before and after, stopped)

`run_tests.py --llm test_live_invented_troubles` (`reports/invented_live/invented-1.md`, `invented-2.md`): eight systems, seeds 21 to 28, qwen3.5:9b, each worded as the game words it, then its trouble twice on the same seed: from code's lists, and invented from two dice words (`system_words.gd`'s invent ask, `trouble.gd`'s `invent`), both worded by the same trouble ask, a plain try ("Go in closer, carefully, and scan it") judged at the first place.

| | Invented answers used | The invent ask | Plain try judged, listed | Plain try judged, invented | Places with someone to deal with |
|---|---|---|---|---|---|
| invented-1 (first wording) | 6 of 8 | 1.4 s | 8 fair | 8 fair | 0 of 12 |
| invented-2 (after the change) | 6 of 8 | 1.4 s | 8 fair | 8 fair | 6 of 12 |

**What the first run showed:** every invented fault was a thing or a machine (a seized gear, a clogged vent, a storm of static), where the lists mix in keepers, crews and creatures; the dice words were taken literally (silt, ash, ice); and two answers were whole sentences longer than the 90 letters allowed, so the lists' rolls stood for those two.

**The one change:** the ask now says the kind and each fault are a thing named, not a sentence, and that the two faults are different sorts, "one is someone or something that can answer back (a person, a crew, a creature, a mind in a machine), the other a machine or a thing"; the letters allowed went from 90 to 120; and a place's line lost a doubled word ("a desert world world" was a slip in the first wording). After it, half the places have someone there (a silent crew on the solar sail, a forgotten keeper in the rings, a dying crewmember in the wreck).

**Left as it is (the round has stopped):** two in eight are still too long and fall back to the lists (different seeds each run); the kind is still sometimes a sentence ("the clockwork heart has stopped beating"); a fault can name something that isn't at its place (a monastery's vent given to the ice giant it orbits); "sentient" storms and spirits on worlds code rolled with no life; the judge marks the plain try fair on every trouble, listed or invented, so this measure doesn't show whether invented troubles are harder to put right. For the tuning round, and for Russell's play.

## YYYY-MM-DD: What was changed

What was asked before and after, on what, with the scores either side, and what it means for what's next.
-->

## 2026-12-25: The card through a play (the models and system memory, before the fix)

`tools/card_watch.py`, one play of 8 minutes: the yard (five pictures, a shape, five hums, the crew), a launch, two jumps. 50 jobs. Record: `reports/card_watch/play-2.md`.

- **Nothing spilled in this play:** the most in ordinary memory was 1.3 GB, of which the desktop's own share is about 0.8 GB and the 9B's 0.7 GB whenever it's loaded.
- **Two models were on the card at once at a hand-over:** at the second jump the music model (3.7 GB) was still there as the painter loaded (5.1 GB): 10.8 of 12.3 GB, the play's peak. The hand-over told the last model to go and didn't wait.
- **The waits were loading, not spilling:** a job straight after a change of model took 19 to 26 s for the 9B, 22 s (median) for the music model, 21 s for the painter after the 9B; the same jobs with the model already there took 2.5 s, 7 s and 5 s. The first hum, after the shaper, took 62 s; a theme after the 9B 47 s. Twelve changes of model in 8 minutes.

Changed after it (`makers.gd`, each maker's `unload`): the hand-over waits for each model's unload to answer before the next loads, and logs how long (`ai_unloaded`).

After it, a second play (`reports/card_watch/play-3.md`: 5.5 minutes, a saved journey, four jumps, 40 jobs): no sample with two models on the card (the first play had the music model and the painter together), the peak 10.4 GB and that the music model alone (7.9 GB while it makes a theme, with its offload switch), ordinary memory 1.3 GB at most. A model leaving takes 0.3 s (the 9B, the painter) to 6 or 7 s (the music model, which answers only once it's gone). Russell: "it works smoothly". Thirteen changes of model in the 5.5 minutes; jumps took 66, 6, 6 and 33 s.
