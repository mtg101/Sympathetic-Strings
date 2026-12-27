# Sympathetic Strings: Architecture

How what's built works. What the game is: [concept.md](concept.md), with every decision in [concept-details.md](concept-details.md). What's still to build: [plan.md](plan.md). What was built when, and why: the [devlog](docs/index.md).

Everything here is built and runs today: the title screen, the yard where a ship is crafted, systems to fly about and put right, the jump between them, and the four makers behind it all, real when the game's played and fakes in the tests.

**Words used here**

- **The storyteller:** the words model, `qwen3.5:9b` in Ollama ("the 9B" in `llm-tuning.md`'s measurements). It names, describes, judges and tells; it never keeps a fact.
- **The painter:** FLUX.2 Klein 4B, in ComfyUI. **The shaper:** TRELLIS.2, which makes a 3D model from a picture. **The composer:** ACE-Step 1.5; its "lego" mode adds one track onto sound that's already there.
- **The card:** the PC's one graphics card, which the four share.
- **The Here page:** the panel about the place the ship's at (`place_panel.gd`). **The Deal with it screen:** where a trouble's dealt with (`situation_panel.gd`). **The Ship panel:** the ship's page in space (`ship_panel.gd`).
- **Journeys** on screen are "games" in the code and the saves.

## Foundations

- **The run log** (`scripts/util/run_log.gd`): one JSON object per line, one file per run, in `logs/` from the editor and the tests, in the user folder in an exported game. Everything the AI is asked and answers goes in it, so a log alone shows what happened. Watchers get each line on the main thread.
- **Seeded randomness** (`scripts/util/seeded_rng.gd`): every random choice comes from a generator made from the journey's seed and a name saying what it's for ("system:3/planets"), so the same seed always gives the same galaxy, and a new use of randomness doesn't shift the others. The hashing is FNV-1a, the same on every platform and Godot version. This is where code's dice (golden rule 3) start.
- **The Game autoload** (`scripts/game.gd`): the open game (a dictionary, saved as JSON), moving between the three scenes, and autosave (`save()` on every arrival; closing the window saves before quitting).
- **The game's own inputs** (`Game.INPUTS`; Godot's `ui_*` ones do the menus):

  | Input | Key | Pad |
  |---|---|---|
  | The system map | M | Back (View) |
  | The galaxy map | G | Y |
  | The next camera view | C | Right stick's click |
  | The Ship panel | S | X |
  | The Here page | P | Left stick's click |
  | Jump | J | Right shoulder |
  | Deal with it | T | Left shoulder |
  | A resonance owed | R | D-pad up |
  | The captain's log | L | D-pad down |

- **Coming to the front.** Started by hand (F5) the game brings its window to the front: made stay-on-top for 0.6 s and asked, and when Windows still refuses (F5 starts Godot from VS Code's background helper), a hidden PowerShell holds Alt for a moment and hands the front over (the taskbar flashes if even that fails; `to_front` in the run log says which). Started with `-- --quiet`, `--behind` or `--minimized` (`tools/launch_quietly.py`'s runs) it stays where it was put.
- **Switches for pictures:** `-- --shot=<file>` saves a picture of the screen after 4 s and quits; the system scene's `-- --open=system_map` (or `galaxy_map`) opens that map at once (both for `tools/take_shots.sh`). `-- --fake` plays on the stand-in makers.
- **Saves** (`scripts/save/save_store.gd`, as KTBT's): one JSON file per game in `user://saves/`, written to `.tmp` and swapped in; what was made for a game is kept in `<id>_made/` beside it and deleted with it. Saves are version 2.
- **A game's shape:** `{version, id, seed, created, last_played, ship, galaxy, where, jumps}` when new, and as it's played: `log` (the captain's log), `channel` (the last twelve messages) and `hinted` (the keys said once). The ship holds `name`, `description`, `sheet`, `resonances`, `crew`, `model`, `picture`, `tunnel_take`, `travel_take` and `hum_file`.
- **The player's words** (`scripts/ui/words_field.gd`): the one field for anything the player types. A line at rest (or `rest_lines`), "…" if there's more; clicked or tabbed to, a TextEdit opens over it in the screen's CanvasLayer (so it covers the rows below rather than pushing them), growing as it's typed, with a count against `max_length` (red past 90%). Enter, Esc or clicking away closes it. Line breaks become spaces. Limits in `ShipSheet.LIMITS`; the field's look in `Style.field_box`/`field_look`.
- **Settings** (`scripts/settings.gd`, `user://settings.cfg`): the options. Tests switch to a file of their own with `use_file`.
- **Two names never to use.** Never name a script's static function `reload`: every script already has one, which recompiles it and resets its static variables. Nor after one of GDScript's own functions, such as `wrap`: a call inside the script goes to the built-in, and the script fails to compile.
- **The window's size:** however the window's left (picked, dragged or maximised) is kept at quit and put back at the next start (`Game.remember_window`, `restore_window`), back on a screen if the one it was on has gone; runs started out of the way leave it alone.
- **Style** (`scripts/ui/style.gd`): colours, panels and fonts; `tip()` gives a control its hover and, if wanted, the hover's heading. Fonts: Exo 2 the project's default (`fonts/`, SIL OFL), Orbitron for the gold headings of 22 px or more and buttons of 24 px or more. The window's icon is `icon.svg` (a star with three strings round it).
- **Hovers** (`scripts/ui/hovers.gd`, Game's child, from KTBT's): every hover is drawn as a card. Godot's own tooltip never shows (`gui/timers/tooltip_delay_sec` is an hour); the card (a heading in Orbitron by a brass bar, the words in a 400 px column, on solid deep blue with a brass edge) opens after 0.45 s beside the mouse, kept inside the window, for the nearest control under it with a `tooltip_text`.

## The title and the Esc menu

- **The title** (`scripts/ui/title.gd`, as KTBT's): the latest five journeys, All journeys two lines each with the whole sheet on hover, and two-click delete; `game_card.gd` says a game in words.
- **The Esc menu** (`scripts/ui/game_menu.gd`) changes with where it's opened, pauses in a system, offers window sizes to jump to (1080p, 1440p: resized and centred), and holds the options.

## The yard

`scripts/yard/yard.gd`: where a ship is written and crafted. Its only light is the ship's own lights (below).

### Two screens

- `yard.gd`'s `mode` is "words" or "crafting".
- **Words:** every field in view at once, each named on its left: the name, the player's own words, the sheet's fields (headed "What the game takes from it", each with a hint of what it sets), the keynote and its cost, with Craft my ship.
- **Crafting:** `craft()` folds the fields into the ship's page, narrows the panel to `PAGE_WIDTH`, and shows the builder strip and Launch. `to_words()` goes back; `BuilderStrip.resume()` paints again only if the pictures' words changed, else reopens the stage it was on, and each stage re-makes its own part only if its own words changed.
- **The ship's page** (`scripts/yard/craft_page.gd`): the name, the words, the keynote, the picked picture, and a row a stage from `BuilderStrip.made_so_far()`. A row made from a line of the sheet shows that line ("From your words", `MADE_FROM`) till the stage has its choice. Re-read three times a second, rebuilt only when it changes.

### A random ship

- `scripts/ship/random_ship.gd`, with `yard.gd`'s `open_on`, `random_ship` and `write_random`: what every new game opens on, and what Another ship writes.
- **Code rolls its makings** from a seed (`ingredients`): one of 24 shapes, 16 pairs of materials, 16 temperaments, 16 oddities, the letter its name begins with, who's aboard, then `TRAVELS` (what's seen on its way, each something the Movement stage can show), `MOVES` (the way it moves, one of twenty) and the colour of what's seen on its way (one of `TravelTake.COLOURS`). Later rolls come after earlier ones, so a seed's older rolls never change.
- **One ask** (`question`, schema "random ship") gives the storyteller those and asks for the nine `PARTS`: name, description, personality, wormhole effect, hum, how it travels, crew, keynote and its cost. `read` tidies the answer and keeps each part inside its field's limit, cut at a word's end ({} if it has no name or description).
- **In the yard:** one at a time (Another ship off while one's written). Every field is greyed out and marked "Writing…" meanwhile (`WordsField.busy_text`: it can't be opened, its words kept under the mark), with Craft my ship and Launch off, and a line over the buttons saying what the dice rolled. It asks first if the fields hold anything typed since they were last filled (`typed`, against `fill`'s snapshot).
- **No answer of use:** code's plain ship from the same roll (`plain`, which is also the fake's). The roll is 1 with the stand-in makers, so the tests see one ship. The six ready-written ships are the tests' (`tests/starting_ships.gd`).

### The builder strip and the launch gate

- **The strip** (`scripts/yard/builder_strip.gd`): eight stages in a row, `STAGES`: Pictures, Shape, Look, Engines, Hum, Movement, Wormhole, Crew. Each stage's foot row comes from `_nav`. The ship is made from the player's words alone.
- **The working bar** (`scripts/yard/working_bar.gd`), under the status line: a moving bar, what's being made in the player's words and the seconds counting, from the makers' own `started` and `finished` signals; "Nothing being made" when the card's idle.
- **The gate** (`done`, `left_to_do`, `_gate`): each Next is off till its stage has its choice, Shape's only when the shape's finished. Launch works only once every stage is done, in order, and its tip lists what's left. In Hum, Movement and Wormhole the first take is picked for the player. A stage whose maker can't answer still counts, with the yard's own ship or the plain hum.
- **Nothing is made for a ship after launch.** A ship with no model, hum, take or portrait kept flies without it (the default ship, the generated hum, plain wormholes, the stand-in face).
- **At Launch** the model (`ship.model`: picture, whole, look, moves) goes into the ship with the picture picked (`ship.picture`: path), the crew, the takes and the hum (`yard.gd`'s `ship_from_fields`), and their files are copied beside the save (`Yard.keep_made`, `SaveStore.keep_made`). Leaving the yard any other way stops whatever's being made.

### The storyteller chooses first

- `scripts/yard/first_pick.gd`, one for each of Look, Engines and the Movement sliders: one small ask of the storyteller ("ship look", "ship engines", "ship bob": numbers on code's dials and picks from code's lists, by schema) sets a stage's controls from the ship's words.
- **Greyed till it answers,** however long; with no answer the controls come free as they stood.
- **All three are asked as Look opens,** so Engines and Movement are set by the time they're reached.
- **Asked once for the same words;** never once the player's touched that stage's controls.
- **The words:** the ship's name and description (and its manner, for Engines and the sliders); for Engines alone, the sheet's How it travels as written, so a changed line asks for the engines again (`move_stage.gd`'s `_engines_of`).
- The Look's ask also says which lights are on, passed to the lights' controls unless the player's set those. It isn't asked for brightness, colour or tint.

### Pictures

- `scripts/yard/pictures_stage.gd`. Craft my ship draws the default ship as a pale outline (`GenericShip.outline`) till a model's made.
- **Five pictures,** painted one at a time from code's frame round the player's words exactly as written (`scripts/ship/picture_prompt.gd`: the whole ship, front three-quarters at eye level, on plain black). The storyteller is asked nothing.
- Each is cut out in the same ComfyUI job (`klein_api.json`: BiRefNet's mask, a background remover, joined on as the PNG's alpha), and shown in five tiles as they come, the first picked till the player picks.
- The picture looked at (hovered, else picked) shows large above the strip, the ship hidden behind it (`preview`).
- The same words keep the set; changed words paint a new one (the set before stopped, and a model made from it let go). The files are in `user://yard/`, emptied when the yard opens.

### Shape

- `scripts/yard/shape_stage.gd`: the picked picture made whole by the ship works (below), about a minute, the stage counting down. The picture shows large till the whole shape comes (`MadeShip`); a different picture's shaping shows that one instead.
- If the shaper fails, the stage says so and the ship has no shape: it flies as the default ship.

### Look

- `scripts/yard/look_stage.gd`: seven sliders, `ShipLooks.DIALS` (shine, metal, brightness, colour, tint, wear, glow), four buttons for what the wear is (`WEAR_KINDS`) and a colour for the glow.
- Kept in the look's string as "sliders:0.8:1:0.5:0.5:0.5:0.4:0,rust,ffaa33". All at their start is the plain look, the model's own material.
- `ShipLooks.material` sets the numbers on `shaders/made_look.gdshader`: the finish, the wear (noise in the model's own space, each kind where it gathers: grime underneath, rust in runs, soot towards the back, moss on top), three on the colours themselves (`bright`, `vivid`, `tint`) and the glow (`glow_kind` 7, `glow_amount`, `glow_tint`).
- **The lights,** under the sliders (`move_stage.gd`'s `lights_box`): a switch and a colour picker for each of `ShipMoves.LAMPS` (running lights, a beacon, and a searchlight at the nose `made_ship.gd` measures: a spot and a faint cone sweeping ahead), with a brightness and a blink slider. Kept in the moves string's third part as "lamps:+:-:ffee00:0.8:0.5".

### Engines

- `scripts/yard/move_stage.gd` is a Node that is the one holder of the `moves` string; the strip places its three boxes (`engines_box`, `bob_box`, `lights_box`).
- **The glow's colour:** a swatch for each of `ShipMoves.ENGINES`' colours, None, and a ColorPickerButton for any other (kept as six hex letters).
- **The style:** `ShipMoves.STYLES`, code's list of seven (plume, beam, twin, triple, rings, sparks, halo), each a row of numbers `made_ship.gd` draws from: how many plumes side by side and their size, how many sparks and how long they last, how many rings run back, how big the flare is. Kept after the colour, "amber:rings"; the plain plume is unwritten.
- **Facing and place** (`_dial`, `place_sliders`): a Faces slider turns the ship about its up (−180 to 180), and three sliders place the engines' glow across, up and along the hull (nose to tail). The yard shows a brass arrow marked Nose (`yard.gd`'s `_nose_arrow`) and swings the view behind the ship as the stage opens.
- `ShipMoves.placed` reads the turn and the place off the end of the moves string (`flies,engines,lights,turn,across,up,along`; absent when nothing's chosen). `made_ship.gd` turns the model as it fits it and measures afresh, so its back, lights and length follow, and `engine_at` puts the glow at the chosen place.

### Hum

- `scripts/yard/hum_stage.gd`, with `scripts/ship/hum_maker.gd`: five buttons, Hum 1 to 5, made one at a time with seeds 1 to 5 when the stage opens (into the yard's folder), each button live as its hum arrives, the first picked. Made afresh only if the words have changed.
- A pick plays at once (`Game.hum.use_file`), and its file goes with the launched ship as `ship["hum_file"]`.
- How a hum is made and played: Music and sound, below.

### Movement

- **How it holds itself** (`move_stage.gd`'s `bob_box`): four sliders, Hover, Quickness, Lean and Sway, each 0 to 1 and kept as "h:q:l:s" in the moves string's first part. `ShipMoves.flying` turns them into the motion `made_ship.gd` flies by. The yard's ship leans back and forth meanwhile so its banking shows.
- **How it travels between places** (`scripts/yard/travel_stage.gd`, under the sliders): five tiles, each a `SubViewport` with a world of its own, a plain dart and its `TravelEffect`, looping every 5 s. The take pointed at or picked also shows on the yard's own ship (`yard.gd`'s `_show_way`). `made()`/`take()` go to `ship_from_fields`.
- How a way of travelling is made and drawn: Travelling between places, below.

### Wormhole

- `scripts/yard/tunnel_stage.gd`: five takes on the sheet's Wormhole effect, each tile a `ColorRect` with its own tunnel material on `sample()` (a plain wormhole's roll). The tiles stay blank ("Making…") while the words are read.
- The take pointed at or picked plays large where the ship is (`large`, `shown()`). `pick` replays its opening and plays `strain_at` on the hum for 6 s.
- `take()` goes into `ship.tunnel_take` at launch only if made from the words as they stand.
- How a take is made and applied: The jump and the tunnel, below.

### Crew

- `scripts/yard/crew_stage.gd`: three cards asked for when it opens, afresh if the name, description or Crew line change. Each can be typed over (name, line or looks) or asked again one at a time. `made()` says whether they're this ship's.
- **Portraits:** `paint_faces` paints the due ones one at a time into the yard's `crew/` folder once the three are named (someone being typed waits till the field's left or Enter). `crew()` sends each with the ship through `Portrait.settled` (a portrait of other words left behind).
- Who the crew are and how a portrait's asked for: The ship's channel, below.

## The ship

- **The ship sheet** (`scripts/ship/ship_sheet.gd`): the sheet's `FIELDS` (personality, wormhole effect, hum, how it travels, crew), the keynote (`sheet.keynote`: what and cost), earned resonances (`ship.resonances`, six at most, `MAX_RESONANCES`), and `double_edged` and `resonance_words` for saying them.
- **The Ship panel** (`scripts/system/ship_panel.gd`: S, X on a pad, or the Ship button): the yard's picture of the ship, cut out (the one its model was made from, else the one picked; `picture_path`), beside its words, sheet, keynote and resonances, its crew (Aboard), "In the tunnel" (`TunnelTake.told`) and "Between places", over the system like the maps.
- **The ship works** (`scripts/ai/ship_works.gd`, Game's child `Game.ship_works`): the player's ship's model from its picked picture, the whole shape alone, on the makers, for the yard only. One ship at a time: a new picture (or a new painting of it, its `key`) stops the one before; `shaped` and `failed` say how it went.
- **The made ship** (`scripts/ship/made_ship.gd`): a model read from its GLB, fitted to the ship's length (3.4) and centred, wearing its look (`ShipLooks.material`; the glow's stand-by colour is the model's own strongest, measured from its corners: `accent_of`).
- **Its motion** (`scripts/ship/ship_moves.gd`): the model sits on a pivot it hovers, banks (from how fast the ship's turning, wherever it's flown) and sways on.
- **Its engines:** at the chosen place, or the centre of its last slice at +Z: an exhaust plume (`shaders/exhaust.gdshader`: streaming noise and travelling bands, hot white at the nozzle), a flare at the nozzle, sparks left behind as it flies and a light on the hull, all longer, brighter and faster with thrust, drawn by the style's numbers.
- **Its lamps:** flares (`shaders/flare.gdshader`, always facing the camera) at its widest points for running lights, at its top for a beacon, and the searchlight at its nose; all measured from its corners.
- A file that can't be read leaves it empty (`path` "") and whoever made it shows the default ship instead. It offers the default ship's calls, so it flies the same.
- **In a journey** (`system_view.gd`'s `make_ship`): the whole model if the ship has one whose file reads, else the default ship, solid, with nothing made for it.
- **The default ship** (`scripts/ship/generic_ship.gd`, `blocks.gd`): plain meshes (hull, nose, cockpit, wings, fin, one to four engines), the glow rising with thrust, faces -Z, built (and rebuilt, `build`) from a layout's numbers (length, span, engines, bulk, hull and trim colours), each `kept` to its range. It's what a ship with no model flies, and what the yard shows till the player's own is made (as a pale outline, `outline`, once painting's begun).
- **The ship's lights** (`scripts/ship/ship_lights.gd`): a key, a fill and a rim, turned with the camera in use so the side seen is lit, lighting only the ship (its meshes marked on their own render layer, again every half-second so a made model put in the default ship's place is lit too). In flight they're beside the star's light, softer. TRELLIS.2 colours a ship unlit, so the lights, not its colours, are what make it read (rule 3: code lights, never changes the AI's colours).

## The galaxy and a system

- **The galaxy's dice** (`scripts/galaxy/galaxy.gd`): a new game's seed makes the galaxy: its band's direction (the same from every system) and the home system. Each roll is from the seed and a name (`system:0/planets`), so adding a roll never shifts the others.
- **A system's rolls:** its star (classes M to O by weight, one in five with a cooler companion), 2 to 7 planets (sizes and widening orbits; the outer ones sometimes giants), sometimes an asteroid belt, its wormholes beyond the planets (each `to: ""` until taken), its sky (how thick the stars).
- **And from `fill`:** the system's mood, each planet's kind (from how warm its orbit is for its star, giants apart) and any life (only on kinds that can hold it), which planets earn a name of their own, 0 to 2 extras beside a planet (places to fly to, one of 16 kinds by weight, `EXTRA_KINDS`: a station, wreck, beacon, mining rig, monastery and the rest), the sound each name begins with, its theme's makings and its trouble.
- Planets are grey, and names are stand-ins ("Home II"), till the system's words come. Each star class's meaning in a line (`CLASS_NOTES`, real astronomy kept by code) is shown by `star_notes` as the status panel's hover.
- **A system in words** (`scripts/galaxy/system_words.gd`): questions to the storyteller, each told the layers before. Code gives every fact, the model only names and looks; an unasked-for name or a place that isn't there is dropped. Names and looks are kept in the system (`sys["words"]`, by place id, with the layers `done`), saved as each layer comes, so a quit loses at most one.
- **The system writer** (`scripts/ai/system_writer.gd`, Game's child `Game.system_writer`) does one system at a time, in this order; its stop cuts short whatever's being asked:
  1. The word layers (`SystemWords.left`): the star (its name, which the system takes, and its look), the sky, the theme (what plays each part), the planets (one list, matched back by id), the maps' words, each extra on its own (`extra:x1` and on), then `invent` and `trouble`.
  2. The log entry for the system just left (`_log`).
  3. The resonance offers (`_offer`).
  4. The theme, composed (`_compose`).
  5. The rocky worlds' maps, painted (`_paint`).
  6. The Here pictures (`_picture`).
  7. The ship's lines for leaving (`Jump.question`).
- The system view starts the writer for anything still missing (stops it on leaving), shows stand-in names until each comes (`worded`), and says a place's look on arriving. The fakes' answers are in `scripts/ai/fake_readings.gd`.
- **The star's look** (`scripts/space/planet_look.gd`, `shaders/`): `star.gdshader` (its class's colour churning in cells, dark spots, limb darkening) with `star_glow.gdshader` on a square turned to the view behind it.
- **A rocky world** is `planet.gdshader`: its painted map (768 x 384, the globe unwrapped, its edges blended in `PlanetLook.texture` so the wrap shows no seam, read with no mipmaps for the same reason) wrapped once on the sphere and turning, lit by the star's light, with an atmosphere's rim on its sunward side, noise clouds and a molten glow, each by kind (`PlanetLook.KINDS`, code's); grey till it's painted. The maps are kept in the journey's made folder (`sys["maps"]` by planet id) and put on as each comes (`painted`).
- **A giant** is `giant.gdshader` (bands from its three picked colours, warped by noise, drifting) with `ring.gdshader` on a flat square for a ringed one. The noise is `noise3d.gdshaderinc`, sampled on the sphere so nothing seams.
- **The extras' looks** (`scripts/space/extra_look.gd`): each of code's sixteen kinds has its own small model built by code from plain shapes (`build`: a station's turning wheel with a lit rim, a lighthouse sweeping two beams, a wreck tumbling in pieces, a shipyard's frame round a half-built hull, a beacon flashing…), sized by its kind (`SIZES`, always well inside the ship's circle round it), a sail and mirrors turned to the star, a ship lying along its orbit. Two of a kind differ a little (a tint, how many spokes), rolled from the system's and the extra's ids, so a place always looks the same. A kind code has no model for is a plain glowing marker.
- `ExtraLook.mark` draws each kind's own mark on the system map, coloured by its sort: lived in (brass), passing or signalling (pale), dead (grey), strange (violet). All code's: no card time, no wait.
- **The sky** (`shaders/starfield.gdshader`, set up by `scripts/space/space_backdrop.gd`): three layers of stars coloured by temperature on a grid over the sky, thicker in the band; the band a gaussian strip of noise with dark dust lanes; a little glow, and a faint fill light. Every random value is from a whole-number hash (pcg3d) with the sky's seed inside it, never a float hash, whose rounding left sharp triangles where cells met.
- **Found systems** (`galaxy.gd`'s `uncharted`, `nameable`, `name_place`, `named`; `jump.gd`'s `through`): a system made through a Resonance wormhole (the hole's `found`) is marked `uncharted` by code, labelled "Uncharted N" with numbered planets, none marked for a name of its own. `system_words.gd` asks the storyteller for no names there (the star and extras asks have an uncharted wording, their schemas without `name`) and drops any it gives.
- **Naming:** the captain names the star, a planet or an extra on the Here page (`place_panel.gd`'s box and `named` signal, `system_view.gd`'s `name_place`): kept as written, 40 letters at most, marked `named` so nothing renames it. The star's name is the system's, and planets still numbered follow it. Labels, title and maps change at once, the channel's told, and the log's facts say the system was uncharted and each name once.
- **A name is carried into the system's written words** (`galaxy.gd`'s `_carry_names` and `swap_names`, called by `name_place`): whole names only, longest first, in one pass ("Uncharted 1 II" becomes that planet's new name, "Uncharted 10" is never touched, a name given twice is carried from the one it then had). The name's a fact, code's to keep (rule 3), and no model's asked.
  - Carried: the looks, the trouble's words (what's wrong, each place's problem, goal and title, an invented kind and fault), the crew's ideas, what the storyteller told of each try (the telling, the judge's why, a crew member's word), the offers not picked (their ingredients too), the ship's lines for leaving.
  - Left as written: the captain's own tries, the log's entries, a resonance picked (in the offers and on the ship: rule 4), and what the maps and music were made from (nothing's remade). A carried text can run past the limit it was cut to; nothing checks limits on load.
- A found system offers five resonances (`resonance.gd`'s `count`), three otherwise.

## In a system

- **The system view** (`scripts/system/system_view.gd`): built from the game, the ship joining the circle round a place on its sunward side, with the status panel, the channel, the maps and the button row.
- **The status panel:** three strings show each part of the theme (lit, sour, or still lost, with where it's held), "being composed" beside them till the theme's made; under them, a line says where something's still wrong (`trouble_line`, the trouble's words on hover), and what of the system is still to come (`still_to_make`: its words, its music, maps, pictures).
- **Messages in space** (`say`) sit in a box above the button row that grows upwards (`toast_box`, at most 720 wide). Arriving says a place's first sentence; the rest is on its Here page.
- **The maps** (`system_map.gd`, `galaxy_map.gd`): each closed by its Back button, its key or Esc; zoomed, turned and moved by `map_view.gd` (the wheel or triggers zoom on the mouse, a right-drag or the right stick turns, a left-drag moves, a click that didn't drag picks); unzoomed and unturned each time it opens. The status panel and buttons hide while one's open. The system map rings the places with something still wrong and says where to go under its heading.
- **The Here page** (`scripts/system/place_panel.gd`, P or Here): the place the ship's at: its name, what it is from code's facts, its words, and its picture. A rocky world's is its map; everything else (the star, giants, extras, wormholes: `SystemWords.pictured`) has a 512 x 512 picture painted after the maps, the place the ship's at first (`SystemWriter.unpictured`), kept in `sys["pictures"]` by id.
- **A Here picture's prompt** is code's frame for its kind (`PICTURE_FRAME`: a star's colour by class, a giant's band colours, an extra's kind) round the look the storyteller already wrote; a wormhole's is from code's facts alone. The painter takes `width`, `height` and `cut` (false: the painting kept whole, not cut out) for these and the maps. Room is kept for one not yet painted, with "Scan in progress" in it (`scanning`).
- **The view** (`scripts/space/orbit_camera.gd`): round a target, dragged or the right stick (dragging down lifts the view over the ship), zoomed by wheel or triggers (4 to 90 units; a notch a quarter closer, the triggers three times a second), eased; turning speed, zoom speed and swapped up and down from the options. The mouse over anything on screen that takes it (a panel, a field) is never the view's. Left alone 3 s, it can drift round (`drift`: the title and the yard).
- **Six views** (`VIEWS`, `set_view`, `next_view`): Free; Chase (behind the ship, its turns eased through); Cinematic (circling, nearer and further); Wide (70 units out); Fly-by (waits ahead by the ship's speed, a few seconds on, alternating sides, and cuts ahead once passed); Shoulder (behind the ship, looking the way it points). Any drag, wheel or stick calls `take_over`: back to Free from where the view is (`_adopt`). Picked from the View row, C or the right stick's click, and kept in the settings (`view/camera`).
- **Flying** (`scripts/space/flight.gd`): a trip's time from its distance (45 units a second plus one, between 3 and 18 s), stopping short of the place by its size. Its speed rises over the first quarter of the time, holds, and falls only in the last eighth to about a third as it arrives (`Flight.eased`: no crawl up to the place). The path is a quadratic curve, bent sideways past the star when the straight line would come within twice its radius.
- **Not flying,** the ship circles the place it's at (`scripts/space/parking_orbit.gd`): a flat circle as far out as a trip stops, joined where the ship is, at 1.5 units a second, the ship turning smoothly to face along it.

## The jump and the tunnel

- **The jump** (`scripts/galaxy/jump.gd`, `scripts/space/tunnel.gd`, `system_view.gd`'s `jump`): at a wormhole (never locked), J or the Jump button. `Jump.through` makes the next system the first time a wormhole's taken (code's dice, at the galaxy map's blank, `DISTANCE` out along the wormhole's angle, its first wormhole linked back). The game's `where` moves there and is saved at once.
- **The tunnel** (Game's child `Game.tunnel`, layer 89): `tunnel.gdshader` over everything, the hum's `strain`, the ship's lines one after another on the channel, a clock. The system writer starts on the new system, and the system scene opens when its words are written (6 s at least, 180 s at most, a safety stop); the new system view fades the tunnel.
- **The ship's lines for leaving** a system are asked last by the system writer (`Jump.question`, from the sheet's personality), kept as `jump_lines`; plain ones if not written.
- **How many wormholes:** a system's made with its way back and none to two wormholes on (`Galaxy.WAYS_ON`; a dead end possible), the home system with one or two (`HOME_WAYS_ON`).
- **A way on found** (`Galaxy.find_way`): the moment all three parts of a system's music are back (sour ones count), code adds one more wormhole, once, in the middle of the widest gap between those it has (its own dice), leading to a blank like any other, kept as `sys["found"]` and marked `found`. The system view puts it in space at once (`_add_wormhole`), saves, says so and has its Here picture painted. It's named `Galaxy.FOUND_NAME` ("Resonance wormhole") and drawn in `Style.RESONANT` in space and on both maps.
- **A wormhole in space** is `wormhole.gdshader` on a square turned to the view: a spiralling throat (the star beyond glimpsed once it's taken), a flickering rim, and the screen behind it (`hint_screen_texture`) bent outward round it. Once its far end is known (taken, or the way back) its label in space, on the system map and on its Here page says where it goes (`Galaxy.leads_to`, `shown_name`: "Wormhole 1 · to Velora").
- **Each wormhole's tunnel is its own** (`Jump.tunnel_look`, code's dice from the two systems' ids sorted, so the same both ways): its light any colour round the wheel and its throat a colour near it (each touched by its end's star), its speed, twist, the fineness of its streaks and rings along it, set on the shader by `tunnel.start(lines, look)`.
- **Every tunnel bends** (its middle moved further the deeper in, along a wandering path of its own: `bend`, `bend_rate`, `bend_seed`) and shifts to a second colour and back along its length (`shift_colour`, `shift`). Three more effects are each rolled on their own (`Jump.EFFECT_CHANCE`, 0.4): sparks flying past, one to four coils of light winding down it either way, and three to eight flat sides with lit corners.
- **The player turns the view** (`tunnel.look`, at most `LOOK_MOST` from straight ahead: a drag, the arrow keys, the pad's right stick, at their turning speed and with up and down swapped if they've asked) and rolls it (`tunnel.roll`: Q and E, the triggers): the view only, nothing steered; each jump starts straight and level. Options has "A calmer wormhole" (`view/calm_wormhole`): no bend, the twist at 0.4 of its own.
- **To look at tunnels without playing to them:** `-- --tunnel=7` shows seed 7's first wormhole over whatever screen starts, N and B stepping through seeds, O through the openings, what code rolled in the corner.
- **A ship's take on the tunnel** (`scripts/ship/tunnel_take.gd`): code's lists (`OPENINGS` fade, iris, tear, fold, pierce, spin, swallow; nine `COLOURS`; `PACES`, `TWISTS`, `PATHS`, `STREAKS`; `EFFECTS`, two at most; `SOUNDS`). `question`/`read`: the storyteller chooses from them by schema enums; anything not on a list is dropped. Kept in the save as `ship.tunnel_take` (with `from`, the words it was made from).
- **Five takes** (`variants(ship, plain, nth)`), no two alike, by dice seeded from the ship's words. With no reading (no words written, no storyteller), code's own (`rolled`). Once `question`'s answer is read (the plain reading), that reading first and four `varied` from it, keeping its opening, colour and effects, and whichever of pace, twist, path, streaks and sound the reading's `spoken_of` says the words speak of, and rolling the rest.
- **A line each** (`readings_question`/`apply_readings`): the storyteller's one line on how each shows the words (`reading`, 90 letters at most), the tile's caption, with `told` on hover.
- **Applied** (`applied(its, ship)`): a wormhole's own `tunnel_look` leaned 0.6 to the ship's colour and shaped by its choices, with `opening` and `sound` added; `system_view.gd`'s `jump` passes it to `Game.tunnel.start`. The shader draws the opening (`opening`, `open` 0 to 1 over `tunnel.gd`'s `OPEN_SECONDS`, a lit rim on its edge; swallow darkens from the edges first), and `tunnel.gd`'s `strain_at` plays the hum's part.

## Travelling between places

- **A ship's way of travelling** (`scripts/ship/travel_take.gd`, `travel_effect.gd`): the tunnel take's pattern, for trips between a system's places.
- **Code's lists:** `TRAILS` (streak, motes, bubbles, smoke, flakes, sparks: each a row of numbers for the specks), `WEIGHTS` (faint, heavy) and `LENGTHS` (short, long), both code's dice alone and never asked, its own `COLOURS` (the tunnel's nine and grey), `AROUNDS` (glow, shell, hoop), `ENDS` (flash, ripple, burst) and the tunnel's `SOUNDS`.
- **The asks:** `question`/`read` ("travel take") is the one plain reading of the sheet's How it travels (`sheet.travel`), with `spoken_of` for around, ends and sound; `variants` makes five by seeded dice, keeping the reading's trail and colour and what's spoken of; `readings_question`/`apply_readings` ("travel readings") a line each. Kept as `ship.travel_take`; none: nothing drawn.
- **`TravelEffect`** is a Node3D child of the ship (`TravelEffect.on(ship, take, length)`; null with nothing to see): a `GPUParticles3D` trail left behind in space (`local_coords` off; on, and streaming back, when `showing` in the yard), a flare, sphere or torus round it, and a flash, ripple or one-shot burst at `end()`.
- **In flight** `system_view.gd` sets `travel.going` through a trip, calls `end()` in `fly_to` and `_arrive`, and sets `Game.hum.strain` from `TravelTake.strain` (a trip's own amounts from the hum as it is: hushed below it, rising above), back to 0 on arriving.

## Troubles

- **Each system's trouble is code's** (`scripts/galaxy/trouble.gd`, `Trouble.roll`, from `Galaxy.fill`): its kind (`KINDS`), which of the theme's three parts is heard from arriving, and which two places hold the other two, each part `lost`, `back` or `sour`, with its tries kept in `sys["trouble"]`, and what's at fault at each place (`FAULTS`, a part's `fault`: a jammed machine, a stranded crew, a keeper who refuses).
- **Invented troubles** (`Trouble.SPARKS`, `sparks`, `to_invent`, `invent`, `leave_listed`): two dice words are kept beside the roll (`trouble["sparks"]`). An `invent` layer comes just before `trouble`: the storyteller is given the two words and what's there and answers `{kind, faults: [{id, fault}]}`. `invent` checks only the form (a phrase for the kind and for every place, 120 letters at most) and puts them in the lists' place, marking `trouble["invented"]` true; an answer of no use, or no storyteller, marks it false and the lists' rolls stand. Asked once a system, and never once a try's been made there. Everything after reads the kind and faults as before.
- **Worded last of a system's layers** (`trouble`): what's wrong, and at each place `wrong:<id>` (the problem there), `goal:<id>` (one verb-first line of what must be done) and `title:<id>`, all built on what's at fault there.
- **A try** (`scripts/galaxy/situation.gd`): what's tried is judged by the storyteller (`Situation.judge`: good, fair or poor, only that); code rolls the outcome by that (`Trouble.outcome`, `ODDS`) and any cost (`Trouble.cost`: what it hits and how long); the storyteller tells it (`Situation.tell`, given code's outcome and cost). Each try's kept (with the judge's mark and why) and saved as it comes.
- **Put right:** once three tries have helped (`Trouble.STEPS`, `steps`), a place's part is back; after six tries (`MOST_TRIES`) it comes back sour (never stuck). Till the last, the teller's told it eases but isn't put right (`Situation.HELPS`).
- **What the teller's told:** how well the try suited the place in plain words (`Situation.SUITED`; never the judge's mark or its why, which it used to say aloud), how near the place is to put right (`Situation.NEAR`), and to end on what's still to do. The goal goes to the judge and the teller (`Situation.scene`).
- **The Deal with it screen** (`scripts/system/situation_panel.gd`, T or Deal with it at such a place) is three side by side: what the captain can use (the ship's words, its keynote and resonances: `Situation.strengths`, the same list the judge is told; the place's look), the talk (speech bubbles, `_bubble`: each try's mark, why and roll, each telling in its outcome's colour, the odds on hover), and a board (`_show_dash`: the music's parts, how near the place is to put right, a block a try coloured by how it went). A header across the top has the place's trouble's own title ("Trouble at <place>" till it's written) over what's wrong, with the goal.
- **Said once:** each system says its trouble once its words are written, or 4 s after coming through (`sys["hinted"]`), the keys too the first time in a journey (`game["hinted"]`).
- **The crew's ideas** (`scripts/crew/ideas.gd`): when the screen opens at a place whose trouble's written, with crew aboard and no ideas yet (`Ideas.wanted`), the panel asks the storyteller once for one idea from each head (`Ideas.question`: the ship as the judge is told it, what's been tried, each person's card, and an approach each from code's dice, `APPROACHES`, no two alike at a place). The answer is `{from, idea}` each, read in code's order by `Ideas.read`, cut to 170 letters, an empty or repeated one dropped.
- They're kept with the place (`part["ideas"]`: `{who, idea, taken}`; `part["ideas_asks"]`, two asks at most, an ask that was only stopped or refused for the queue not counted). The screen's usable throughout: a line says the crew are thinking, then a row of cards above the box (`_show_ideas`, `_idea_card`: a button holding the person's face, name, department and idea, whole on hover), the talk 112 px shorter while there are any.
- **Taking one** (`take_idea`) marks it taken and calls `try_it(idea, who)`: the same judge, roll, cost and telling as any try. The try keeps `by` and `by_name`, shown over the captain's bubble, said in the channel's fact (`system_view.gd`'s `_fact_of`) and the log's (`CaptainsLog.facts`).
- **A word on the captain's own try:** after it's kept and shown, `_ask_word` (not waited for) asks for one line from one of the crew (`Ideas.speaker`: code's dice by the place and which try; `Ideas.word_question`: the try, how code had it go, the telling), kept on the try (`word`: `{who, says}`) and shown under its telling with their face. With nobody aboard or no storyteller neither is asked.

## Resonances and the log

- **Offers** (`scripts/galaxy/resonance.gd`): each system put right offers three (five in a found system), one picked. Code rolls each offer's two ingredients from what's in the system (`ingredients`: its star, mood, what broke its music, what was at fault at each place, its planets and extras by name, its music's tempo and key and what plays each part; shuffled by the system's own dice, nothing used twice; not kept, as the same seed rolls the same).
- **Worded** by the system writer straight after the system's other words, before its theme (`_offer`: one ask, `Resonance.question`, told the ship's name, its own words, its keynote and what it already carries, and each numbered pair; a name, a gift and a cost each). Read back in order (`read`: each cut to its limit at a word's end, an offer left out or empty replaced by code's plain one, `plain`) and kept as `sys["offers"]` (`{name, what, cost, from}`). Not worded at all, `Resonance.offers` gives the plain ones.
- **Owed** once the system's put right and till it's picked or left (`owed`: `Trouble.solved` and no `sys["resonance"]`). `pick` is code's bookkeeping: the offer goes into `ship["resonances"]` (`from` the system's name), `sys["resonance"]` says which (-1: left behind, `leave`), once a system. With six already it needs one to let go, never the keynote, which isn't among them.
- **The resonance panel** (`scripts/system/resonance_panel.gd`) deals the offers as cards side by side (`_offer_card`: the whole card a button, what it's made from under each; five narrower cards on a wider row). With the ship full, picking one shows the six to let one go; Leave it behind takes none; Later (Esc) puts it off. It opens by itself when the Deal with it screen is closed on a system just put right, and by the A resonance button or R while one's owed.
- The judge and the Deal with it screen read every earned resonance as they do the keynote (`Situation.strengths`), and the Ship panel lists them (`ShipSheet.resonance_words`: "Name: what, but cost"). Not built: growing and souring.
- **The captain's log** (`scripts/galaxy/captains_log.gd`, `scripts/system/log_panel.gd`): one entry a jump, about the stay in the system just left. At the jump `CaptainsLog.enter` keeps code's facts of the stay in `game["log"]` (`facts`: each try's words and how code's dice had it go, its cost, each part back or sour, the system put right, the wormhole found, the resonance taken or left, what was named; never the judge's fit), and what's now been told (`told`), so a later stay in the same system tells only what's new.
- **Its words:** `system_writer.gd`'s `_log` asks the storyteller for the newest unworded entries (`unworded`: two a run, each asked twice at most) with `question` (the ship's words as the judge gets them, the yard's personality as its manner, what was wrong there, every fact), and `keep` cuts the answer to 800 letters at a sentence's end; `logged` tells the open page. Till then, or with no storyteller, `text` is the facts as plain lines.
- **The page** (L, the Log button): the newest forty entries, each with one of its system's Here pictures and, its theme made, Hear its music (`theme_player.play` on that system as it stands: the parts back, a sour one bent); closing the page plays the present system's again.

## The ship's channel

- **The crew** (`scripts/crew/crew.gd`): the nine `DEPARTMENTS`, the manners and things, and the crew's asks. They live in `ship["crew"]`, made in the yard and never named in flight: a ship with no `crew` kept has nobody aboard and its AI talks alone.
- **The asks:** `rolled` (three cards by dice seeded from the ship's own words); `question`/`read` (a name, a line and `looks` each: a few words on how they look, cut at `LOOKS_LIMIT`, 80 letters, for the painter); `again_question`/`read_again` for one person; `plain` (known by department); `nobody` (the Crew line says none).
- **With a Crew line on the sheet** the storyteller also picks each department, held to the nine by the schema, none twice, and each person's answer starts with `written`: the captain's words for them, copied by the model and not kept.
- **A portrait's ask** (`scripts/crew/portrait.gd`'s `ask`): code's `FRAME` round the person's looks, which come first (or "one person" for someone with none), then their name, department and line and the Crew line, as written. The ship's description isn't in it. 384 px, kept whole, with a seed of their own from the name, department and line.
- A card keeps `portrait` (the file) and `portrait_of` (the words it was painted from, `words`), so `due` is true for someone with none or typed over since, till it's been tried `Crew.ASKS` times (`portrait_asks`).
- **A face** (`scripts/crew/face.gd`): the small square that shows one: the picture, or a stand-in showing "…". On the Crew stage's cards (64 px), the ship's page in the yard (44 px), each channel row (36 px; the ship's AI has the ship's own picture) and the Ship panel's Aboard (56 px).
- **A burst** (`scripts/crew/chatter.gd`): `speakers` (code's dice, the ship's AI three times as likely, nobody twice running), `topic`, `question` (the sheet's personality, given as the ship's AI's own, one of the voices aboard and never describing the scene; the crew's cards, the last eight messages, a fact or a topic, the speakers in order; answer `{from, says}` each, `from` an enum of names and not read), `burst`, `keep` (the last twelve in `game["channel"]`), `room` (twelve a system, `sys["chatter"]`).
- **The chatterer** (`scripts/crew/chatterer.gd`, `Game.chatter`, off under test but in its own tests) looks twice a second while a journey's aboard (`board`/`leave`, the system view's) and asks only when `card_free()`: no maker busy or waiting, the system writer and ship works idle. It makes its bursts ahead only while the storyteller has the card, fetching it back only once it's run dry.
- **In order:** a burst about the latest `happened` fact (kept 60 s); two everyday bursts `kept`; one of those shown every 120 s. `fill` shows a kept burst at once (the jump); `post` puts a message straight on (the tunnel's lines; a fact said plainly under the first speaker's name when the storyteller's no use); a burst's messages come 2.5 s apart; a failed ask rests it 30 s.
- **Facts** come from `system_view.gd`: arriving from a jump, a try kept (`_fact_of`), a resonance picked, a place named.
- **On screen** (`scripts/system/channel_panel.gd`): a fixed height set by its owner, its rows in a clipped window: from the top while they fit, then the newest at the foot and the oldest cut off the top, no scroll bar; always shown, "Quiet for now." when empty. One in the system view from under the status box to the view buttons, one in the tunnel at the top left. Hovering a message shows `Crew.hover`: that person in full.

## Music and sound

- **A system's theme** (`scripts/galaxy/theme.gd`, `scripts/ai/composer.gd` and its two kinds, `scripts/sound/theme_player.gd`): each system's music, three parts, each its own sound.
- **Code rolls its makings** (`SystemTheme.roll`): a tempo and how often a minor key from its mood (`MOODS`), a key, a seed; kept in `sys["theme"]` (`bpm`, `key`, `seed`, `words`, `track`, `files`).
- **The storyteller says only what plays each part** (the `theme` layer: a line each for the low part, the percussion and the melody, the melody's kind picked from the music model's own track names, `MELODY`; anything else it adds is never read). With no storyteller, code's plain instruments (`PLAIN`).
- **Composed** through `Game.makers.compose` (card `music`, the card to itself): `SystemTheme.ask` gives the parts in the order they're made, the low one from words alone, then the percussion and the melody each added onto what's there.
- **The real composer** (`scripts/ai/ace_composer.gd`) talks to the music server (`tools/made/music_server.py`, port 8198, in ACE-Step's own Python, its folder in `tools/acestep_path.txt`; it loads nothing till the first theme; started with `--offload`, ACE-Step's `offload_to_cpu`: only the piece in use on the card). ACE-Step 1.5's base model: text to music for the bass, then lego for each other part onto code's mix of those before, so each comes back alone.
- Code brings every part to the same loudness (so one that's back is always heard), fades its ends so the loop turns over, and writes it as Ogg; a part that came out all but empty is reported (`quiet`). `/rest` drops the model from the card; `/stop` ends a theme after the part it's on.
- **The fake** (`scripts/ai/fake_composer.gd`) writes three short WAVs in the tempo and key, taking the real one's time.
- The system writer keeps the three files beside the journey and says `composed`; a failure (no ACE-Step, say) is logged and not tried again that run, and the game plays on without music. A new system's music comes about half a minute after arriving.
- **The theme player** (`Game.theme_player`) starts the three parts in the same frame, looping in step, each on a bus of its own sent to the Music bus (its level in the options): a lost part silent, a part back at full, a sour one a little under and bent flat by its bus's pitch shift (`SystemTheme.levels`, `sour`: the trouble's facts, code's); a part coming back swells in over 3 s. It plays on under the maps and the menu, fades at a jump and at the title; going back to a system plays the same files.
- **The generated hum** (`scripts/sound/ship_hum.gd`): made by code as it plays from a few numbers (no file), never a steady tone: three voices a little out of tune beating slowly, the pitch wandering about 1%, each overtone swelling on its own cycle, the whole breathing on three cycles that never line up (7, 11, 17 s), the top softened, a breath of noise under it; the slow values worked out every 64 samples and eased between. Kept by Game so it carries on between screens; on its own "Hum" bus, made by `settings.gd` with its level.
- **Which hum plays:** the title uses `GENERIC`, the yard too till a hum's picked, a journey its ship's own made hum, or the generated one if it has none. Louder and higher under thrust; `strain` raises its pitch, wavers it and beats its voices hard.
- **Each ship's own hum** (`scripts/ship/hum_maker.gd`): a sound file the composer makes from the captain's Hum words (`HumMaker.words`: the sheet's Hum, else the description) inside code's `FRAME`, asked like a theme with one part, `hum`, and `loop_s`. The music server then cuts off the model's soft start and dying end, blends the sound's last 1.5 s into its first 1.5 and cuts those off, so the 9 s left runs on into itself (12 s asked for: at 16 s hums came out pulsing on the beat).
- `ship_hum.gd` plays a made hum on a second player (`use_ship`, `use_file`: read as the themes are, looping), its pitch and level raised by thrust and strain, the generated hum silent meanwhile; a file that can't be read falls back to the generated hum.
- **Quiet in the background** (`scripts/sound/background_quiet.gd`, from KTBT): Game hears the window's focus (a click or key proves it's in front; launched behind, it starts quiet and its first focus-out is it coming forward) and sets `Settings.behind`; the master bus is muted while behind if the option's on. `sound_front` in the run log.

## The makers

`scripts/ai/`, Game's child `Game.makers`: the storyteller, the painter, the shaper and the composer, and the card they share.

### The card and its queue

- `makers.gd` gives the card one heavy job at a time: a job waits its turn (`ask`, `paint`, `shape`, `compose` are all awaited).
- **Who stays:** the painter alone (`KEPT`) stays on the card once loaded. Any other has the card to itself, so every maker is told to `unload()` first, and the painter loads again after (`ai_card` in the run log, with every `ai_ask` and `ai_answer`).
- **A limit:** at most `MAX_WAITING` (6) jobs wait; past that an ask is refused at once (`FULL`, `ai_full` in the log: golden rule 1). `stop()` stops the job on the card and drops every one waiting.
- **The hand-over:** `_turn` waits for each maker's `unload` to answer before the next model loads (`ai_unloaded` in the run log), so two are never on the card together. The jobs waiting are taken model by model (`_next`: the longest-waiting job for the model already on the card, up to `RUN` six in a row, then the longest-waiting of another's), since a change of model costs 7 to 26 s of loading.
- `tools/card_watch.py` (a try-out tool) watches the card through a play and sets each job beside what the card held.

### The bases and the fakes

- **Each maker is a base:** `words.gd` (JSON kept to a schema, its `title` naming the question); `painter.gd` (a PNG from words, with `width`, `height`, `cut` and an optional reference picture); `shaper.gd` (a GLB from a picture, and `load_model` to read any GLB back; `Shaper.ROUGH` remains for the fake); `composer.gd`.
- **`fake_words.gd`** answers a test's scripted replies first, then `answers[title]` (a test's Callable per question), then the game's own questions read in code (`fake_readings.gd`: the system's layers, the takes, the crew, the invented trouble and the rest, by the schema's title), else every field the schema asks for, empty, all shaped to the schema as Ollama's are.
- **`fake_painter.gd`** draws a placeholder ship cut out on clear black, its colour from the words (or a reference picture's, if one's given), its proportions from the seed. **`fake_shaper.gd`** makes a smooth whole shape wearing the picture (or a blocky rough one), written as GLB.
- **The fakes take as long as real models** (`fake_time.gd`: each model's making and its load, from measured times), so waiting is felt and tested; tests set `FakeTime.scale` to 0, and `FakeTime.overrides` to slow one step alone.

### The real ones

- Used when the game's played (`Game.wants_real_makers`: not headless, not gdUnit's tests, not GitHub's `--shot=` pictures, not `--fake`). `Makers.start_up` gets the painter's, shaper's and composer's servers ready as the game starts (servers only: nothing's painted or loaded onto the card); each is started with no window, and stopped when the game ends if the game started it.
- **`ollama_words.gd`:** `qwen3.5:9b` through Ollama on `127.0.0.1:11434` (thinking off, replies capped, stop hangs up, unload sends keep_alive 0, a 90 s timeout).
- **`comfy_painter.gd`:** Klein 4B in ComfyUI on port 8188 (`tools/made/klein_api.json`, 384 px, 2 steps). Started again as the yard opens or a picture's wanted, if it isn't up. Its unload keeps Klein in ordinary memory (`free_memory` false), its models off the card after each picture (`--disable-smart-memory`). `is_starting` lets the working bar say the first picture waits for it.
- **`trellis_shaper.gd`:** the shape server (`tools/made/shape_server.py --whole-only`, port 8199, in the Python in `tools/shape_python.txt`). It makes whole shapes only.
- **`trellis_whole.gd`,** inside it: the picture is handed to the painter's ComfyUI through its input folder with `tools/made/trellis_api.json`; the shape it saves is finished by the shape server's `/whole`: its corner colours from linear light to sRGB, and turned to face as the picture shows it (TRELLIS.2 sets a thing square but not facing the view): its outline fitted to the picture's cut-out over turn and tilt, near-ties settled by where its colourful parts land, and a long ship's front from back three-quarters by a perspective view; the nose is the long end toward the viewer.
- `Shaper.load_model` gives a model whose file brings no materials (coloured on its corners) a material that shows those colours.
- **`ace_composer.gd`:** above, under Music and sound.

### The loading badge

- `scripts/ui/loading_badge.gd`, Game's child, at the top of every screen: a brass spinner and words while a model loads or its server starts (`Makers.loading()`, each maker saying its own: ComfyUI starting; the storyteller's first ask since it was let go; the fakes' loads).
- Otherwise it says what's being made now and for how long (`Makers.working()`: "Composing: this system's music · 0:42, 2 more waiting"), so a slow job shows; hidden when nothing is. It names jobs in plain words (`plain`), never code's ids.

## Older saves

Behaviour kept so a journey saved by an earlier build still loads. Saves are upgraded as they're read (`save_store.gd`; version 2).

- **The galaxy:** `Galaxy.fill` fills later rolls (mood, kinds, extras, theme, trouble) into an older save's systems, finds the way on for a system already put right, and renames an older found wormhole. A system saved with two or three wormholes keeps them (`rolls` says which dice made it). A tunnel's newer dice are rolled after the old, so a known wormhole keeps its colours and speed.
- **A system's words:** a done `extras` layer counts for every extra. A trouble worded before places had goals is worded again while it's untried (`SystemWords._trouble_stale`).
- **The ship sheet:** `ShipSheet.upgrade` turns an older ship's features into the keynote (the first) and `earlier_features`. An older sheet's Looks field (`OLD_FIELDS`) is still shown, never asked for.
- **The ship's shape:** a journey saved with `ship.blocks` is still built from them; a `ship.picture` with `changes` is read and the changes ignored.
- **Its look:** a named look ("chrome,rusted,aura": a finish from `FINISHES`, a wear from `WEARS`, a glow from `GLOWS`; `OLDER` for the first three) is still read and worn as it was, and shown as its nearest sliders (`ShipLooks.shown`).
- **Its moves:** a ready-made way's name in the first part (`FLIES`: steady, graceful and the rest) still flies exactly as it did; one light alone in its usual colour is still written "running" or "beacon" (`LIGHTS`); a string without a style, a turn or a place means the plain plume, the game's own facing and the back.
- **The crew:** someone with no `looks` is painted as "one person".

## Where things are

| Where | What |
|---|---|
| `scenes/` | The title screen, the yard, the system (each a Node3D with its script) |
| `scripts/game.gd`, `scripts/settings.gd` | The autoload; the options |
| `scripts/util/` | The run log, seeded randomness |
| `scripts/save/` | Saving games |
| `scripts/galaxy/` | Code's dice and facts: the galaxy, the jump, a system's words, theme, trouble, situations, resonances, the log |
| `scripts/space/` | What's seen in space: the sky, planets' and extras' looks, the tunnel, the view, flying |
| `scripts/ship/` | The ship: its sheet, looks, moves, takes, hum, the made and default ships, the random ship |
| `scripts/crew/` | The crew, their portraits and ideas, the channel's chatter |
| `scripts/yard/` | The yard, its builder strip and stages |
| `scripts/system/` | The system scene, its maps and panels |
| `scripts/sound/` | The hum, the theme player, quiet in the background |
| `scripts/ui/` | The title, the Esc menu, style, hovers, the loading badge, the words field |
| `scripts/ai/` | The makers, the card they share, their fakes, the system writer and the ship works |
| `shaders/` | The sky, stars, planets, giants and rings, wormholes and the tunnel, the made ship's look, exhaust and flares |
| `fonts/` | Exo 2 and Orbitron (in Git LFS) |
| `tests/unit/`, `tests/live/` | gdUnit4 tests: headless on the fakes; live against the local models, opt-in |
| `tests/starting_ships.gd` | Six ready-written ships for the tests |
| `tools/` | The test runner, the plan check and commit gate, the Git LFS check, the quiet launcher, and the try-out tools |
| `tools/made/` | The shape and music servers, and the ComfyUI recipes |
| `docs/` | The devlog, served by GitHub Pages |
| `addons/gdUnit4/` | The test framework (MIT, in plain git) |

## Decisions made

- **Godot 4.7.2 and GDScript,** as WAISAD, so its picture-to-3D pipeline comes over as it is.
- **One repo, everything committed to `main`,** planning in Markdown, not GitHub Issues (as WAISAD and KTBT).
