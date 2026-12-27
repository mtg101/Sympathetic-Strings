# Sympathetic Strings: Plan details

Each part's own to-dos and risks still open: context for when a step or a playtest points at a part. The order of the work is in [plan.md](plan.md). What was built and why is in the [devlog](docs/index.md), how it works in [architecture.md](architecture.md), the decisions in [concept-details.md](concept-details.md), the model's measured faults in [llm-tuning.md](llm-tuning.md) and the plan's Known faults list: none of that is repeated here.

## The jump

- **The tunnel,** left unless play shows it: the hint line is there all through every jump; the arrow keys also move the focus among the buttons hidden under the tunnel; a view turned far shows the dark beyond the tube's wall; its cost on the card isn't measured.
- **The jump's making isn't retimed.** The storyteller and the painter take turns on the card now, so a jump's pictures alone may take about 30 s where 15 s was timed. Russell judges in play whether a jump's too long.
- **The game's own drawing** on the card beside the models wasn't in any timing.

## The ship's channel

- **A written Crew line not kept to** (rule 4's at stake): if it still misses someone, ask for the captain's people first, in an ask of their own. The cards can be typed over meanwhile.
- **The crew answer's `written` slot** (the captain's words copied, not kept) has no length limit said. The `looks` slot has one (80 letters) and cuts mid-word.
- **A burst asked a moment before the player does something** keeps them waiting 1 to 2 s behind it.
- **The chatter brings the storyteller onto the card** and pushes the painter off, so pictures asked next pay a reload.
- **The trouble's costs name "a crew member, shaken" and "a passenger taken aboard",** which nothing ties to these people.
- **The kept bursts aren't saved,** so a journey opened again makes two afresh.
- **With no storyteller,** code's plain lines may read worse than silence.
- **The channel's messages take the mouse** for their hovers, so a drag that starts on the panel doesn't turn the camera.
- **The Ship page still has the "What the game takes from it" heading** the yard's sheet lost.
- **A system that's had its twelve bursts stays silent on a return,** facts too.
- **The arrival fact keeps 60 s,** so it's mostly dropped while a new system's being made.
- **A burst's answer is read in code's order,** so a reordered answer puts words under the wrong name.
- **Only "None" exactly means nobody aboard** ("nobody but me" gets three crew); a written Crew line whose ask fails gets code-rolled departments.
- **Nothing of older talk survives past the twelve kept.**
- **Not built:** each person's own memory; the captain typing into the channel; crew affected by costs.
- **Nothing can be changed after launch:** a picked take, a hum or the ship's words have no edit or refit screen. For when refits are picked.

## The ship

**Its words**

- **The words field** (`words_field.gd`) cuts what's put in it to its limit and turns line breaks into spaces. A refit or edit screen that reloads a saved ship into it must never cut or flatten text saved before the limits (rule 4): show it whole and let only the player shorten it, with a test.
- **A long description** could run past what the painter reads well: the prompt's length is capped, not measured.
- **The pictures' frame** is "A spaceship hovering in mid-air". To tune only if Russell picks it (`tools/frame_try.py`): one round on the same seeds and ships, stopping when a boat-like description reads as a ship for space in 3 of 4 pictures with nothing added to the cube and sphere and no shadow under any ship, or after two rounds.
- **The random ship:** `TRAVELS` and `MOVES` are tied to the Movement stage's lists only by a comment (no test checks it). It needs the storyteller (2 s, 20 s or more if the model's loading); that wait isn't measured in the yard.

**The yard's waits**

- **Grey till the storyteller's chosen:** with no let-go, a storyteller that hangs greys Look for up to 90 s (its timeout), Engines 180 s, the bob 270 s. If play shows it, a shorter timeout for these three asks.
- **While the whole shape's made** it has the card to itself (about 45 s), so anything asked then waits.
- **Crafting a ship is longer for everyone now.** To time once: words to launch with every first choice taken, the five hums above all.
- **The waits other than the shape's say "Making…"** with no time left; the shape's time left is one fixed guess (60 s), not measured as it goes.
- **The storyteller and the painter swap on the card** through the Crew stage (names, then faces: 20 s or so a change, and again for Someone else), and in the Wormhole stage if pictures are still being painted.
- **A crew ask stopped for something else** is only asked again when the Crew stage is next opened.
- **The fakes' times are out of date:** a picture is 1.3 s in `fake_time.gd`, 2.9 s for real.

**Its shape and facing**

- **The back measured from the mesh** is unchecked on odd shapes (a sphere, a ring); `reports/shape_try/odd-1/` has models to check it on. A ship that looks the same both ways has no nose to find, and a picture drawn from behind faces the ship backwards: the player turns it at Engines.
- **Not checked by anyone:** that the whaler, needle and whale still start nose first.
- **The turn is about the ship's up only,** so a ship lying on its side or nose-up can't be righted.
- **The look's wear and glow are drawn in the model's own space** (soot toward the back, seams nose to tail), so they don't follow a turn.
- **A turn carried onto a new picture** the game faces rightly makes that one wrong ("As the game faced it" puts it back).
- **At a turn that isn't a quarter turn** the ship may come out a different size (unchecked on the slider).
- **Engines put at a far corner** with no hull near sit in empty space.
- **The ship is fitted and measured afresh at each 5-degree step** of the turn slider, which may stutter on a heavy model.
- **Nothing in a made ship is marked as glowing,** so a ship whose words make it glow stays dark unless the player turns up the Glow slider. Baked textures come back only if a chrome or glass ship looks wrong once lit.

**Set by eye, with Russell watching** (written before anyone saw them)

- **Engines' styles:** sizes, the rings' speed and fade, the halo's size, twin and triple plumes' spacing on a narrow back. A style's sparks and rings follow the glow's colour only.
- **Look sliders' ranges:** Brightness, Colour, the Tint's warm and cool casts, where the clear coat comes in on Shine, the glow's strength and soft edge.
- **The searchlight:** its cone's size and faintness, its sweep.
- **The way of travelling:** the trail's size, length and brightness on a real ship; the glow, bubble and hoop's size; the flash and ripple. The effect may hide the ship or the place it's flying to. Its hum change on a trip has amounts nobody's heard, and may be too little on a short trip.
- **The large wormhole view,** which covers the ship while the stage is open; the nose arrow's size and the view's angle at Engines.
- **The six wormhole openings** have never been seen drawn (the tests run with no screen).

**The stages, other things left**

- **The eight stage names** fit only at 16 px and 10 px apart; the Look stage's rows are tight in the strip; the stage controls weren't re-laid for the wider strip.
- **The colour pickers are Godot's own pop-ups,** unstyled, and may open off the strip's edge.
- **Once a stage's controls are touched** the storyteller never chooses there again in that visit to the yard, even for Another ship. To clear on a new ship.
- **An engine style is forgotten in the save** while the colour is None.
- **Quickness drives both the bob's speed and how fast it leans:** split if it reads wrong.
- **Running lights in a picked colour** lose their red and green.
- **Sliders' numbers are kept in the save:** keep each as 0 to 1 and never re-scale, or old ships change.
- **`travel_take.gd`'s `COLOURS`** is a copy of the tunnel's nine plus grey, not a reference, so the two can drift.
- **The takes:** the dice add an effect the words never asked for to about half the wormhole takes, which may read as noise; five live tunnels on small tiles may be too small to tell apart, or slow on a weak card; the tunnel's list of things is small, so words about leaves or water can only become a colour, a pace and coils (more things a tunnel can carry is the fix if the lines aren't enough); a take can't be changed once launched.
- **The strip's own Craft my ship button and start box** are never seen now and can come out.
- **The yard's page and the Ship panel in flight** are two pieces of code saying similar things: one, if they drift. The page is read from the strip three times a second, so a made line can be a third of a second late.
- **Not in the crafting review:** what can happen without a click (the first picture shaped at once?), and how the game explains the sheet.

**The crew's portraits**

- **A face never painted shows "…" for good** in flight, which reads as still coming.
- **A typed-over person keeps the old face** on the card till the new one comes.
- **The channel's rows are a little taller** with a face on each; the faces are 64 px in the yard, and a long department name is cut short.
- **Not in it:** a face of its own for the ship's AI, portraits that change with mood, choosing between several portraits of one person.

**The real makers in play**

- **ComfyUI and the shape server start on every launch,** even to load a journey and fly (the card and about 30 s of loading, unwanted then).
- **If Godot crashes they're left running;** the next launch finds them answering and uses them. One already answering on a port (another project's, or one started by hand) is used with whatever switches it has, so the spill into ordinary memory can come back.
- **The shadow cut's two thresholds** (`FAINTEST`, `SOLID`) were set on one try's four pictures: recheck on the odd-shapes set (the thin needle's cut-out is fragile).
- **A picture is 384 px,** shown large at 420: whether 512 is worth its time is Russell's to say.

**Later**

- **Resonances growing and souring:** a retelling is a new line kept beside the words it was earned with, never a rewrite; the save holds both, with a test. Code rolls when and which way (at most once per resonance per system).
- **Moving parts:** a try-out of PartCrafter and Hunyuan3D-Part on this card, measured for time, memory and whether a ring or dish comes out as its own part. Not planned round until measured.

## The view and the maps

- **The "Still being made" line** counts this system's words, music, maps and pictures only, not the log entry or the offers. It can say "being made" when nothing's making it: with no painter or words model set up, after a painting fails, or after a theme was refused or stopped (it stays till the system's next opened).
- **The system map:** a thing still being made isn't shown by name and kind.
- **Names over places in space overlap** where places line up. Spread or fade them when the view is next worked on.
- **The galaxy map:** picking a known system doesn't autopilot there (Later, with how a journey ends).

## The systems

- **Words:** a long planet list restates each kind flatly (a question a planet, if it reads flat in play); names are sometimes everyday ones ("Logan"); two systems rolling the same sound sound alike.
- **The sky's words describe only what's drawn** (the band, the stars, a second sun, a belt). Nebulae, clusters and the rare objects (pulsar, black hole, supernova) aren't drawn yet.
- **Maps:** an earth-like world can still come out with Earth's continents (code could roll how its land lies); giants' colours are drab. Both only if they look wrong in play.
- **Maps take 5.5 s each and the painter's load 31 s,** so a system of seven rocky worlds can't have them all inside a jump: the place the ship's at goes first.
- **A hitch the first time a system opens** (its shaders compiled): if there is one, warm them on the title screen.
- **Here pictures:** a giant's picture doesn't always show the band colours its words picked; a system's wormholes look alike. Pictures not done when the player jumps are painted the next time the system's open.
- **The other places** (the plan's Later): moons and comets rolled by code and worded by the storyteller, moons painted as small planets, comets by shader; the extras in 3D from their Here pictures; the belt's rocks and dwarf planets. Done when every one on five seeds looks like its words.
- **Alien ships of the game's own,** met in a system: not until places are done.
- **Loops back to somewhere known:** Later.
- **Extras in 3D inside a jump:** with the quick shaper gone, an extra goes from its picture straight to the whole shape, and the shaper (16 to 106 s a shape) is too slow inside a jump. Open for when extras are made in 3D.

## Music and sound

- **Speed,** left as it is unless Russell sees it stutter (`tools/card_watch.py` watches a play). If picked up: the player's own try can wait behind up to six pictures, about 30 s; ComfyUI's unload answers before its memory's gone; the storyteller stays on the card five minutes after the game's closed; an unload that fails is logged only as slow; a hand-over shows no badge while the last model leaves.
- **The music model's room on the card:** about 8 GB of the 12 while it works. If it spills, `offload_dit_to_cpu` or quantization next, measured.
- **After the music model or the shaper takes the card,** reloading the others (about 50 s) must be done before the next jump, or it lands in it.
- **The card's turns:** while a theme's made the storyteller is off the card, so a try just then waits; and the place the ship's at gets its picture about 26 s later than it did. Letting the music go isn't waited for: watch for a slow first picture.
- **A new system's music comes about half a minute after arriving.**
- **The music server** starts on every launch, is left running if Godot crashes, and one already answering on its port is used as it is.
- **A sour part** is bent a third of a semitone flat, which adds a few tens of milliseconds to it: whether it reads as sour, and whether it's heard as late, are Russell's ear.
- **In time and in key together:** checked on every theme Russell listens to.
- **Themes told apart only just:** the closest pair (a blue giant and a pulsar, both fast and driving) are nearly as close as one theme's own halves. Descriptions that differ in speed and instruments, not just mood, matter.
- **The hum:** five are made in turn behind whatever else the card's doing; the loop is 9 s, so a strong shape in it can be heard coming round; some seeds come out as pulses or go silent part way, and can't be remade one alone; a hum that came out all but empty is still offered, and picked if it's first; with no Hum words the whole description is sent, unmeasured; old hum files stay in the yard's folder.
- **Still to do:** the hum straining as the ship nears a wormhole (it strains in the tunnel already) and stuttering when damaged.
- **Themes made ahead:** making the theme behind each untaken wormhole while the player's still in the system before, so music is there on arrival. Choosing a wormhole by ear was dropped (26 Dec); whether to make them ahead was never decided.

## Situations

- **Costs do nothing yet:** code rolls and keeps each try's cost, but nothing reads them: "until the next port" never ends, a passenger taken aboard isn't in the save, and later tries aren't told what the ship's already paid. Resonances could be what a cost bites on.
- **Does a resonance's cost matter in a situation,** or is it only flavour? Not known till played.
- **Different ships get different options from the same situation:** to test by playing the same system with two ships.
- **The storyteller's wait at each try** (two questions, a few seconds each, longer behind a picture being painted).
- **The trouble's worded last,** so a place can be opened while its problem and goal are still being written.
- **An invented trouble is asked for once,** so a system whose answer was no use keeps the lists' for good. Russell's play is the only check that an invented trouble can be put right.
- **`tests/live/test_live_situation.gd` copies `situation_panel.gd`'s try logic by hand** and can drift.
- **A judge that says yes:** measured, it doesn't lean to good; play watches how often each mark comes up.
- **The crew's ideas:**
  - The ideas may be the best tries, so the captain stops thinking of their own. An idea has no better odds for being theirs.
  - They're asked once a place, so after a few tries they can be stale.
  - They're asked when the screen first opens, and a try typed in that moment waits behind them.
  - A word still being asked when the screen's closed arrives unseen and shows next time; it isn't put on the channel, where the burst about the same try may say much the same.
  - The cards take 112 px from the talk while any are open (set blind).
  - An invented trouble and the ideas offered for it may agree too neatly.
  - Not in it: better odds for a crew member's idea, ideas asked again after tries, the crew arguing, the ship's AI offering one.

## The wormhole and resonances

- **Found systems:** a kept resonance on the ship still says "From Uncharted 1" after the star's named (storing the system's id would fix it); a captain's name that's an everyday word ("Star"), given a second name, is swapped wherever that word stands, in the case it was written in the system's words; names can only be given at the place the ship is at, not from the maps; five offers draw on ten things from the system, and a small system repeats some; the fifth card's width is a first guess.
- **A dead end says nothing of itself** till you open the map.
- **The moment a wormhole rings open** is a line of words and a new label, no more.
- **Resonance cards:** a card grows taller if its words need it (not seen with long real words); Leave it behind is one click beside Later, with no asking and no undoing; a pick put off is never asked for again but by its button; offers are worded on arriving, so they can't speak of how the system was put right; with no storyteller the plain offers are dull.

## The captain's log

- **The system you're in has no entry till you leave it,** so a journey that ends without a jump away logs nothing of its last system (to settle with how a journey ends).
- **An entry's picture** is whichever of its system's Here pictures was painted first, not chosen.
- **A long list of tries** (twelve at most a stay) is all given to the storyteller, which may skip some.
- **An ask that fails** isn't counted against an entry's two, so it's asked again at each later system till answered.
- **The log's ask** on going back to a finished system can bring the storyteller onto the card for the log alone.
- **Hear its music** plays a system as it stands now, not as it was left.
- **The page is rebuilt whole** (forty pictures read from disk) each time it's opened: a hitch on a long journey, perhaps.
- **The voyage published as a page:** the plan's Later.

## Tests and tools

- **GitHub's screenshots** (`tools/take_shots.sh`) draw no text on any screen now; probably the fonts under the software renderer. Fix when the screens are next looked at; till then the layout tests still catch squeezed or off-screen words.

## Risks to the whole

- **Sameness.** Small models repeat themselves; twenty systems that read alike would sink the game. Code's dice are the answer; play checks it.
- **Situations that are dull.** One play is one play: watched in every play.
