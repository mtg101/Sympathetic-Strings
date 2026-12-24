# Sympathetic Strings: Plan details

Each part's own to-dos and risks: context for when a step or a playtest points at a part. The order of the work is in [plan.md](plan.md); kept up the same way (only what's left).

## The 60-second jump

- The jump's own making: the new system's text layers and its pictures. Its star, mood and theme were settled before, while the player was in the system behind it.
- Timed (24 Dec, `tools/jump_try.py`, results in `llm-tuning.md`): 37.6 s for the most the dice give (7 planets, 2 ships) with the 9B, Klein and TripoSR kept loaded; 97.5 s for 4 planets when they were loaded in turn. So the models are loaded once, before the first jump, and kept. Risks left: the game's own drawing on the card beside them (not in the timing), and ACE-Step and TRELLIS.2 (the theme and the whole models, in the system) pushing the kept models off the card; measured when the jump is built in the game.
- The dice are GDScript, from `seeded_rng.gd`, in the game from the first build.

## The ship

- The ship sheet's reading: one question, the player's text in, the sheet's fields out; the player corrects it (the yard has the fields typed by hand for now). Checked against rule 4 (nothing the player wrote is lost or contradicted).
- Resonances replace the features (concept, 24 Dec). Built: the yard's one keynote, the Ship panel in space, and the save upgrade that keeps every older feature (the first as the keynote, the rest as written). Still to do: earning them. The three offers are made before the system's last part comes back (their ingredients are known from the start of its situation), so picking one never waits (rule 2). Earned resonances come with situations, when a system can first be put right. Does the 9B give costs that matter in a situation, or only flavour? And what does code roll for a resonance's three offers, so the AI never makes one from nothing? Six earned at most, on top of the keynote (built that way). A resonance retold as it grows or sours is a new line kept beside the words it was earned with, never a rewrite: the save holds both, with a test. Code rolls when and which way (at most once per resonance per system); the AI only words it.
- The words field (`words_field.gd`) cuts what's put in it to its limit and turns line breaks into spaces. Nothing saved goes through it yet; a refit or edit screen that reloads a saved ship into it must never cut or flatten text saved before the limits (rule 4): show it whole and let only the player shorten it, with a test.
- Later: a ship that can refuse or obey grudgingly, to be negotiated with (the concept's "When it disagrees").
- The yard's ship builder (four pictures from the words alone, a rough then whole shape, three looks; the blocks stage taken out, Russell, 24 Dec 2026, as it pulled every ship towards a space plane) comes over from WAISAD's picture-to-3D pipeline (FLUX.2 Klein through ComfyUI, TripoSR, TRELLIS.2); the generic ship stands in until then. Risk: loading models in turn (the language model, Klein, TripoSR, TRELLIS.2) took 15 to 42 s each in the jump timing (24 Dec, `llm-tuning.md`), so the yard loads the 9B, Klein and TripoSR once and keeps them; the waits left are the first loads and TRELLIS.2's whole model (45 s with its load in the jump timing; 84 s with its load and 16 to 41 s loaded in the odd-shapes test). A whole model finished in the first flight (40 to 100 s and a switch) must be done before the first jump starts, or it eats into the jump's 60 s: the first flight is long enough, or the first jump waits for it behind the wormhole. What code needs to know about a made ship (its size, where its back is for the engine glow) it measures from the mesh (rule 3); measuring the back is a risk on odd shapes (a sphere, a ring), still unchecked (the odd-shapes test's models in `reports/shape_try/odd-1/` are there to check it on). The painter's prompt is the player's words as written in code's frame, the 9B only picking the background colour from code's list (24 Dec: a smaller question than rewriting the words, which could lose them, rule 4). Risk: a long description could run past what the painter reads well, so the prompt's length is capped and measured. Risk: on a ship that looks the same both ways (a cube, a sphere) the mesh alone can't say which end is the back; every picture is asked from one fixed view (WAISAD's front three-quarters), so the back is known from the view, and the measure only checks it. Built first on the fake makers (`scripts/ai/`), with the jump timing's times in `fake_time.gd` (TRELLIS.2's load not timed alone, so its 45 s split by guess) and the 9B, Klein and TripoSR kept on the card together as the timing found; when the real models come in, the yard's waits are measured again. Repaints have no limit on how many, so the yard keeps at most one waiting repaint per picture (a newer ask replaces it), and the makers refuse past eight jobs waiting (rule 1). Built on the fakes: pictures and shape (the blocks stage before it, taken out 24 Dec) (rough, then whole, carrying on after launch; one ship's shapes at a time), launching at any stage with the picture picked and the words for its changes kept, and a whole model lost to a quit made again when its journey loads (never stopping another journey's). Risk: that remake runs TRELLIS.2 (45 s, the card to itself) while the player's in space, so when jumps are built a jump must wait for it behind the wormhole, or the remake waits until after the jump. The fake models come as GLB with the picture as their texture; when TRELLIS.2's real ones come, check they load and fit the same (`MadeShip`), and that the looks still read on a real texture. While TRELLIS.2 makes the whole model it has the card to itself, so a repaint or a prompt asked then waits up to about 45 s, plus the kept models' loads (15 to 42 s each): measured with the real models, and if it keeps the player waiting, the whole model starts only when the player's done asking (at Launch, or after a pause).
- The yard's steps, in more detail (from the plan, 25 Dec): the 9B's background pick measured on the same seeds before and after any change (`llm-tuning.md`: how often the colour it picks is on the ship and spoils the cut-out); TRELLIS.2's colours at the mesh's corners (as WAISAD's) against its baked textures, kept if they look better and fit the time; each real model tried in the yard before the next, its waits measured against the jump timing's; the animations stop when, on two real made ships, the glow sits at the back and the ship hovers and banks (tuning how it moves comes after the whole game plays).
- From the odd-shapes test (24 Dec, `llm-tuning.md`): TRELLIS.2's whole shapes held all five odd ships, but TripoSR's rough ones failed on two (a sphere came out a helmet, a thin needle a slab in the background's colour, its cut-out lost on so thin a thing). The rough shape is only shown for the half-minute before the whole one, so it stays, but a rough shape that's wrong could be worse than the outline: when the real models go in, if TripoSR is wrong on 2 or more of the first 5 real yard ships, the picture is shown (on a card in 3D) until the whole shape comes, in place of the rough one. The black cube came out whole nearly black (its green glow lost), and the sphere faceted: whether TRELLIS.2's baked textures do better is the yard's textures question.
- The yard made smooth (Russell, 24 Dec, his first look): the steps through painting are clunky (Paint my ship, pick a tile, Next: shape, then a look), and the description against the sheet needed explaining (Looks came off the sheet, the sheet renamed "What the game takes from it" with a hint on each field, as a first fix). Worked on once the real models are in, when the real waits are known: what can happen without a click (the first picture shaped at once?), and how the game explains the sheet (the ship's own voice, perhaps).
- Moving parts later: a try-out of PartCrafter (a mesh made in parts from a picture) and Hunyuan3D-Part (a finished mesh split into parts) on this card, measured for time, memory and whether a ship's ring or dish comes out as its own part; code then moves the part. Not planned round until measured.

## The view and the maps

- The system map: built; still to do, a thing still being made shown by name and kind (when things are made).
- Names over places in space overlap where places line up (seen in the first pictures, 24 Dec); on the maps, zooming parts them (the first look). Spread or fade the ones in space when the view is next worked on.
- Both maps zoom, turn and move (`map_view.gd`), fresh each time they open.
- The galaxy map: built; still to do, picking a known system autopilots there through the systems between (with jumping).

## Games, saves and options

- Built: the journeys list ("games" in the code), autosave (on every arrival and on closing; after each jump, situation and refit as they come), the Esc menu with sound and view options.
- Still to do: a voice group in the options, with the ship's voice. (Older saves are read and upgraded, never refused: built, save version 2.)

## The systems

- The layers in order, each told about the ones before: star, sky, theme, planets, extras, situation, parts of the theme.
- The sky: one shader, its settings from the AI's words (colours, shapes, how thick the stars are), its contents from code's dice; the rare objects (pulsar, black hole, supernova) as dice ingredients a situation can use. Brighter than real, real kinds only; one galaxy, its band the same way everywhere (the concept).
- What code rolls for each layer, so the AI never picks from nothing (play says whether it's enough).
- What's made is kept: the same place, the same tune, on a return.
- The map: wormholes per system, dead ends, loops back to somewhere known.

## Music and sound

- The hum: built (made by code, generic till a ship has its own). Still to do: each ship's own hum, the AI turning the sheet's Hum words into its numbers (pitch, overtones, detune, drift, breath, air, warmth); straining near a wormhole and stuttering when damaged.

- One theme per system from the star and a mood; the next system's theme settled before the jump, so it can leak through near the wormhole.
- The ship's own theme inside each system's music: tried when the music comes in, if ACE-Step can be asked for it; dropped if not (wanted, not essential).
- **Themes are made a part at a time** (decided 25 Dec, concept's "Themes"): a bass line from words, then percussion and a melody added by ACE-Step 1.5's lego on its base model, each its own track (`tools/layer_try.py`, `llm-tuning.md`); code sets each part's level, though no level can rescue a part that's empty or wrong. Splitting a finished theme (filters, Demucs stems, a prompt naming three layers; 24 to 25 Dec) was dropped: some parts came out nearly empty.
- **Who words each part:** in the try-outs the instruments are hand-written stand-ins; in the game the storyteller words each part's instrument from code's star and mood (rule 3), measured like any prompt.
- **In time and in key together:** lego is meant to follow its context, and Russell heard one theme play well together; checked again on every theme he listens to, and in the game.
- The console's strings light up as parts return, so nobody has to rely on hearing.

## Situations

- Code keeps the facts and rolls the outcome; the AI judges how well the attempt fits (good, fair, poor) and tells what happened. Never stuck: a part always comes back, sour if things went badly.
- Different ships get different options from the same situation: tested by playing the same system with two ships.
- Tried in text (24 Dec, `tools/situation_try.py`, three plays with the 9B as the player; `llm-tuning.md`). It runs end to end. Russell played it (25 Dec, in the try-out pages): "quite interesting", so situations go ahead; the asking is fixed when they come into the game:
  - **The judge leans "good":** 7 of 10 ideas good, none poor; an idea repeated word for word was judged good again.
  - **The teller broke rule 4:** it decided the engineer could no longer talk to the machinery, against the player's own words, and made costs permanent (a crew member's voice lost for ever). A cost's facts are code's (rule 3): code rolls what it hits and keeps it; the teller only tells it.
  - **The teller's telling:** it echoes the player's words, once replayed the last telling whole, lets the mechanics show ("the dice say", "2 of 3 steps"), drifts between I, you and we, and opened the wormhole a step early.

## The captain's log

- One entry per jump in the ship's voice, a picture and the theme with each; the voyage published as a page.

## Tests and tools

- GitHub's screenshots (`tools/take_shots.sh`, the `screenshots` job) now draw no text on any screen; the first ones did (they caught the maps' squeezed titles). Probably the fonts under the software renderer. Fix when the screens are next looked at (Russell, 24 Dec: into the plan, later); till then the layout tests still catch squeezed or off-screen words.

## Risks

- **The music.** Measured on five themes (24 Dec): told apart by their sound's fingerprints, but the closest pair (a triumphant blue giant and a tense pulsar, both fast and driving) only just; descriptions that differ in speed and instruments, not just mood, will matter. Russell's listen (25 Dec): they all sound good; made a part at a time (25 Dec, `lego-5`) they're told apart only just: the closest pair (the blue giant and the pulsar again) 0.068, against a theme's own halves' 0.063, closer than the split themes (0.134); making the bass first seems to pull them together. Russell listened to all five (25 Dec): "they all work well"; checked again in the game, with real systems' themes. Not yet known: whether they loop.
- **Making a theme in time.** Timed (25 Dec, ACE-Step's base model): 6.6 s to load, then 15 to 28 s a 45 s theme in three parts, no splitting. The themes behind every new wormhole are made while the player's in a system.
- **A judge that always says yes.** Small models asked to judge the player's attempt tend to favour it; code rolls the outcome, but a judge that always says "good" still tilts the odds. Play watches how often each judgement comes up.
- **Sameness.** Small models repeat themselves; twenty systems that read alike would sink the game. Code's dice are the answer the concept gives; play checks it.
- **Situations that are dull in text.** Russell's first play in text was "quite interesting" (25 Dec); still played again as soon as they're in the game, since one play is one play.
- **The card.** Timed (24 Dec): loading in turn put a jump at 97.5 s; with the 9B, Klein and TripoSR kept loaded, 37.6 s at the dice's most. So they stay loaded. The risk left: after ACE-Step's base model (4.5 GB) or TRELLIS.2 take the card in a system, reloading the kept ones (about 50 s) must be done before the next jump, or it lands in it.
