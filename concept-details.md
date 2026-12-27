# Concept, in detail: Sympathetic Strings

Every decision as it was made, with who made it and when: the long form of [concept.md](concept.md), which says what the game is in a couple of pages. A decision goes in here when it's made; concept.md changes only when the shape of the game does. If they disagree on a detail, this page is right; on the overall shape, concept.md is. Some entries record what was built first and has since changed: the later entry in the same section stands.

Words used here: **the storyteller** (also "the 9B" or "the words model") is `qwen3.5:9b`, the language model run on the player's PC; **Klein** is the painter (FLUX.2 Klein); **the Here page** is the panel about the place the ship's at; **lego** is ACE-Step's way of adding one track onto music that's already there.

> The universe is made of strings, and every star system is a chord. Your ship is the instrument that can hear them.

Sympathetic strings are the ones on an instrument that nobody plays: they sound because others nearby are sounding.

## The pitch

You describe a spaceship and it's built for you: its looks, its character, its crew, what makes it special and what that costs. Together you travel through wormholes into systems nobody has seen, made by AI as you jump. Each has its own music, and something there has broken it. Put it right and the way onward opens.

Your ship keeps the log. When you get home, the voyage becomes a web page you can share: the story, the pictures and the music.

**The ship is yours. The galaxy is the AI's.** All the AI runs on the player's own PC.

## Why it's shaped this way

It comes from what WAISAD ("When All Is Said and Done") showed. There, anything the player said had to be made, so there was no limit on what was wanted: things were named faster than the graphics card could make them. The models also had to share a full card, and training brought smaller and smaller gains.

So here:

- **A fixed amount to make.** Code decides how many things a system has. The queue always empties.
- **One heavy job at a time.** The game has stages, and each stage has the card to itself; loading a model can take longer than the making (timed 24 Dec 2026), so a model is kept loaded where it fits (the painter); the storyteller and the painter don't fit together beside the game itself (they spilled out of the card's memory, 24 Dec), so they take turns. The music model and the whole-ship maker take turns too: models are moved on and off the card as needed (Russell, 24 Dec 2026).
- **Small questions.** The AI is asked for one narrow thing at a time, never a whole world at once.

## The loop

Putting a system right is one thing, its trouble, its music, its new wormhole and its resonance together (Russell, 25 Dec 2026):

1. **Arrive.** Only one part of the system's theme is heard; something's wrong, and the trouble names two other places to go (*later:* a varying number of steps).
2. **Look round.** Choose where to go (the star, planets, stations and the like; moons and belts *later*) and the ship flies itself there: no steering by hand.
3. **Deal with it in your own words** at each place; each put right brings back another part of the tune.
4. **The system put right,** the tune whole: a new wormhole is revealed, and a resonance is left in the ship (pick one of three; of five in a system found through a Resonance wormhole).
5. **Wormholes are never locked:** a system has none to two wormholes out when it's made (beside the way back), and putting it right always finds one more (Russell, 25 Dec 2026). The home system always has at least one way out, so the first jump never waits on the first trouble (Russell, 25 Dec 2026). The system a wormhole found this way leads to is better for it (below, under the resonances).
6. **Jump.** The ship writes its log, and the next system is made.

**The jump, first build** (Russell, 25 Dec 2026): built in three steps: the system in words (the 9B describing what code's dice rolled), its star and planets painted from those words (the other places later), then the jump itself. How long it may take is judged in play, not by a timed test (Russell, 25 Dec 2026). While the next system's made, the player sees the wormhole tunnel (each wormhole's its own, rolled by code from the two systems it joins, the same both ways: its colours, speed, twist, streaks and rings; Russell, 25 Dec 2026) and hears the hum strain, with a line or two from the ship in its own voice, written ahead. A wormhole whose far end is known (taken, or the way back) says where it leads, in space, on the map and on its Here page (Russell, 25 Dec 2026).

**Flying** (decided 23 Dec 2026): code sets how long each trip takes, so the distance can hide what's still being made. The ship always flies itself; there's no steering by hand, even to the wormhole (Russell, 25 Dec 2026). In space nothing sits still: when it isn't travelling, the ship circles whatever it's near, the star, a planet or a wormhole (Russell, 24 Dec 2026).

*Later (not built; how a journey ends is still to decide):* you can autopilot back through any system you know. A trip out and back home is **one voyage, and one published log**. The ship and the map carry on into the next voyage.

## The view and the maps

(Russell, 23 Dec 2026.)

- **The normal view is your ship, from outside,** third person. The player moves the view round it, and zooms in and out: right up to the hull, or far enough out to see the ship small against the system. The ship was made in the yard, so looking closely shows what was chosen there; its whole model is always finished before launch, and a ship whose shape couldn't be made flies as the yard's own ship (Russell, 26 Dec 2026). Six views to pick from, by button or C (Russell, 24 Dec 2026): Free (the player's own), Chase, Cinematic, Fly-by, Wide and Over the shoulder (looking the way the ship points); touching the view hands it back to Free.
- **The system map** shows the star, planets, stations and the wormholes, laid out by code (moons and belts: *later*). Pick something on it and the ship flies there. Something still being made is shown as what it is, named, before it can be seen close.
- **The galaxy map** shows the systems you know and the wormholes joining them. Pick a known system and the ship autopilots there through the systems on the way (*later*). Each wormhole not yet taken is a line to a blank: nothing about what's beyond (decided 23 Dec 2026; its theme leaking through near it was dropped, 26 Dec 2026).
- Both maps draw only what code already knows (the map belongs to code), so they cost nothing to make and are never out of step with the game.

## Games, saves and options

As in KTBT and WAISAD (Russell, 23 Dec 2026):

- **A journey is one galaxy and its ship,** with every voyage taken in it; the player sees "journeys", never "games" (Russell, 24 Dec 2026; the code and save files still say game). The opening screen lists the journeys, each in two lines (the ship, where it's got to and when it was last played; the whole sheet on hover): carry one on, start a new one (a new ship in the yard, a new galaxy), or delete one, which asks first.
- **Autosave, always.** No save button and no "your progress will be lost": the game saves after each jump, each situation and when the window closes. Close it at any time and next time it carries on.
- **The format:** one human-readable JSON file per game in Godot's `user://saves/`, with what was made for it (pictures, models, themes) kept beside it, so a game reloads without making anything again. Deleting a game deletes those too; a voyage's published log is a page of its own, so it stays.
- **Esc** pauses: Resume, Options, then in a system Save and quit to title and Save and quit to desktop (in the yard Back to title, on the title screen Quit). **Options** on a page of their own, in groups (sound, the view), with the keys and pad help at the foot; the menus work with keys, mouse or a pad.

## The ship

The player writes it in plain text, and that text is always kept as the original. Every field has a length limit, so what the AI is fed stays small (Russell, 24 Dec 2026: the name 40 letters, their own words 600, each other field 120); each is one paragraph, shown as a line and opened whole to edit. The player also types a short **ship sheet**; everything later uses it, so prompts stay small. How it looks isn't on the sheet (Russell, 24 Dec 2026): the description says that, and the pictures are painted from it; each field on the sheet sets one thing in the game (the ship's voice, its wormhole, its hum, how it travels, its crew), and the yard says so ("What the game takes from it").

| On the sheet | Example |
|---|---|
| Personality and voice | Gloomy, fond of you, hums when nervous |
| Its keynote: the one thing that makes it this ship, with its cost (the first resonance) | Whale-song pipes that can sing a lost part back, but they only know sad songs |
| Resonances, earned on the way (below) | A tuning fork from Vela's broken bell, but it rings when you lie |
| Wormhole effect | Tears space like wet paper |
| Hum | Low, with a groan in it |
| How it travels | Slides along a thread of green light |
| Crew (empty: rolled; "None": the ship's AI alone) | Three old whalers who never learned to whisper |

**Resonances** (Russell, 24 Dec 2026; they replace the sheet's features). Each system you put right leaves something resonating in your ship, as a sympathetic string rings when its note is played nearby. They're what makes each journey's ship unlike any other's, and the game a kind of roguelike: unique, double-edged things that change the story, but made and read by the AI rather than drawn from a fixed list.
- **The keynote** is the first: written by the player in the yard, the one thing that makes this ship (its unique selling point, the hook a hero has). It's the player's own words, so it's never dropped or reworded (rule 4).
- **One earned per system put right,** never at the AI's say. Code rolls the ingredients, two things of that system for each of three offers, and the AI words each as a resonance; the player picks one. As built (25 Dec 2026): the three are worded when you arrive, with the system's other words, so the pick never waits and the jump isn't made longer (rule 2); the pick opens when the system's put right, can be put off, and a captain may leave all three behind.
- **Each is double-edged,** an upside and a cost, as the features were: the cost is what gives situations something to bite on.
- **Read the way situations are read:** when the player says what they try, the AI judges how well it fits, resonances included (good, fair or poor), and code rolls the outcome. The AI never decides what a resonance does by itself.
- **Six earned at most, on top of the keynote** (Russell, 24 Dec 2026: the keynote is the ship's own, not earned). Earning a seventh means letting one go, the player's choice, never the keynote. They go in the log, and the ship speaks of them on the channel.
- **Each makes sense on its own** (Russell, 25 Dec 2026): a name, what it is and does, and its drawback, never "it does this"; picked from three cards side by side, as a roguelike deals them.
- **They can grow or sour** (Russell, 24 Dec 2026): the AI may retell one as the journey goes on, but only as a new line added beside it; the words it was earned with, and the keynote, are never changed (rule 4). Code decides when one is retold and which way it goes, from what happened (a poor outcome sours it), at most once per resonance per system; the AI only words it. A retelling isn't a new resonance, so it doesn't count toward the six.

**Found systems.** A wormhole rung open by a system put right is a Resonance wormhole (Russell, 25 Dec 2026), its own colour in space and on the maps. The system it leads to is better for being found (Russell, 26 Dec 2026): uncharted, so the captain names its star and places (on the Here page; the storyteller gives no names there, and planets still numbered follow the star's name), and with a better pick of resonances (five offers, not three). Built 26 Dec 2026. When a place is named, the old name is swapped for the new one in that system's written words (Russell, 27 Dec 2026: "rewrite the name instead" of keeping it from the storyteller); the log's entries, the captain's own tries and resonances already picked stay as written. Not what makes it special: more wormholes (a crossroads is the easier system to find, not the rarer), or rare sights from a list of code's (nothing of the AI's in that).

**When it disagrees** (decided 23 Dec 2026) it says so in its own voice, does it anyway, and remembers it in the log. The player stays in charge. *Later:* a ship that can refuse on strong enough grounds, or obeys grudgingly at a cost, so you have to negotiate with your ship's AI: very much in keeping, once the simple version plays.

**The ship's channel** (Russell, 25 Dec 2026): the ship and its crew are always talking, in something like the ship's own Slack or Discord. The ship's AI is the most frequent talker, in its own personality; the crew talk about what's going on in the game and about ordinary life aboard (their jobs, their lives, food). They only chatter when the graphics card is free to run the storyteller, never while it's making something else. Decided (Russell, 25 Dec 2026):
- **Who talks:** the ship's AI and three heads of department, from code's list of nine (engineering, security, medical, logistics, the bridge, comms, science, the galley, navigation), chosen in a yard step of their own (below). The ship's AI speaks under the ship's name. Never more than three beside the AI (rule 1).
- **Made for each ship, from its own words:** a Crew line on the sheet (120 letters, empty by default). Empty: code rolls the three departments. It's a quick description of who's aboard, which the three are made from and kept apart from (Russell, 25 Dec 2026). Filled in: the 9B picks the three departments that fit the player's words, from code's list (rule 3), and names and words the people, never against those words (rule 4). A person the player doesn't like can be asked again, one at a time, or their name and line typed over. "None": the ship's AI talks alone, to you. Kept for the whole journey.
- **One shared memory, all code's:** the last twelve messages and the journey's facts; each person's fixed card (name, department, manner, their thing) keeps them themselves. A line or two of their own each only if they read flat in play.
- **On screen:** a narrow panel under the system's name and status box, always there even when empty (Russell, 25 Dec 2026), a fixed height from that box down to the view buttons, each message fading in a few seconds apart as if typed, the newest at the foot and older ones going off the top: no scroll bar, you see what you see (Russell, 25 Dec 2026); hovering a message, a crew card in the yard or a name on the Ship page shows that person in full (name, department, their line). There's no page of the whole channel now it's always on screen, and what's gone off the top isn't kept line by line: only the last twelve are, for the window and for what the next burst is told (Russell, 25 Dec 2026). A burst when something happens and one of everyday talk every two minutes or so, twelve bursts a system at most (rule 1).
- **Each of the crew has a portrait** (Russell, 26 Dec 2026): painted by Klein as part of crafting the ship, from how they look (a few words the storyteller gives with their name and line, the captain's to type over: Russell, 26 Dec 2026), their name, department and line and the Crew line, each as written (rule 4; the ship's own description was taken out of the painter's ask, 26 Dec 2026), in code's frame; three at most, one painting at a time (rule 1). A plain stand-in ("…") shows till each comes; they're painted before launch, none in flight, and someone whose face couldn't be painted keeps the stand-in (Russell, 26 Dec 2026). Someone typed over or asked again gets a new one. Shown on the yard's crew cards, small beside each one's lines on the channel (the ship's AI has the ship's own picture), and on the Ship panel; kept with the ship, for when the crew help with a trouble.
- **The crew help with a trouble** (Russell, 25 Dec 2026; built 26 Dec): on the Deal with it screen each head of department aboard, shown by their portrait, offers one idea of their own for the trouble at that place: three at most a place, one a head, asked for together (rule 1). The storyteller words them from the ship as written (rule 4), the place, what's been tried, who each person is and an approach code rolls for each, so the three differ (rule 3). The screen opens without them and they come in when they're worded (rule 2). Pressing one tries it: a try like any other, judged and rolled by the same code with the same odds, and marked as theirs in the talk, on the channel and in the log. After a try of the captain's own, one of the crew (code's dice) says a line on it under the telling; the next try never waits for that. With nobody aboard, or no storyteller, there are no ideas and no word.
- **The captain reads, and doesn't type in,** in the first version; answering back comes after it's played, if wanted.
- **With no storyteller:** code's plain lines about what's just happened, under the crew's names.
- **The tunnel's lines move into the channel;** toasts stay for the game's own facts (a part back, a wormhole found), so facts never depend on the chatter.
- **The chatter may bring the storyteller onto the card,** but only when nothing else is working or waiting.
- *Later:* crew joining and leaving as things happen on the journey.

**The yard** (Russell, 24 Dec 2026; made from the words alone, Russell, 24 Dec 2026): the player describes the ship and the yard makes a 3D model of it, textured and moving, from those words. Nothing starts from a kit or a fixed shape, so a cube, a needle or a whale is made as it was written (rule 4). It runs in stages, each offering a choice, and every stage is done, in order, before launch (Russell, 26 Dec 2026: crafting as one flow, below): asked to launch sooner, the game says what's left to do. Nothing is made for a ship after launch; a ship whose maker failed in the yard flies without that thing, and with no pictures or no shape it flies as the yard's own ship, a plain space plane (which the tests use).
**The stages now** (Russell, 26 Dec 2026: the stages re-cut, the order his; all built). The words come first: the name and the player's own description, the only thing the ship is made from. Then, in order:

1. **Pictures:** the painter's prompt is the player's description exactly as written, in a frame code writes (hovering in mid-air, so a ship described like a boat is still off the water, seen at eye level, on plain black: WAISAD's lessons, and black, Russell, 24 Dec 2026, as no bright colour bleeds onto the ship and Klein draws no shadow on it); each picture is cut out in the painter's own job and shown on its own on the yard's backdrop. The words model isn't asked anything (it once picked a bright background colour that wasn't on the ship; black needs no pick). The painter makes five from it, one at a time, each shown as it comes. Nothing else guides the painting, so nothing can contradict the words. The player picks one; none right, they change their words and all five are painted again (the same words keep the five there are; asking for a change to one picture was taken out, Russell, 26 Dec 2026: never used, and it painted a different ship).
2. **Shape:** the picked picture is made whole from every side, with its colours, shown large while it's made (about a minute).
3. **Look:** sliders in place of the rows of effects (none looked good on a made ship): Shine, Metal, Brightness, Colour, Tint, Wear (grime, rust, soot or moss) and Glow (its colour chosen); and the lights, moved from Moves: running lights, a beacon and a searchlight, each on or off with its own colour, with brightness and blink sliders. Its controls are sliders since 26 Dec (the first cut, below, was rows of effects).
4. **Engines:** the glow's colour (nine common ones, or any colour of the player's own from a picker), the engines' style from code's list (plume, beam, twin, triple, rings, sparks, halo: Russell, 26 Dec, more than the cone and its sparks), where they sit, and which way the ship faces. The player chooses which way their ship faces and where its engines sit (Russell, 25 Dec 2026), on sliders with a nose arrow, the engines placed anywhere along its length (the crafting review, 26 Dec 2026); the game's guess from the picture is only where that starts. Theirs once chosen, like the rest of the sheet (rule 4).
5. **Hum** (Russell, 25 Dec 2026): five made by the music model from the sheet's Hum words, each heard as it arrives, one picked ("The hum", below).
6. **Movement:** two kinds.
   - *How it bobs along:* four sliders (Hover, Quickness, Lean, Sway) in place of the five ready-made ways, set to start with by the storyteller from the ship's words, greyed out till it has (Russell, 26 Dec), and then the player's to drag.
   - *How it travels between places* comes from a new box on the sheet, How it travels ("What it's like as it flies from place to place"), filled in on every random ship like the rest: five takes to choose between, each shown moving on a stand-in (what it leaves behind, what's round it, what's seen as it sets off and arrives, its colour and what the hum does: code's lists, the storyteller reading the words and saying of each take how it shows them); none picked, it flies as every ship does.
7. **Wormhole** (its take on the tunnel; Russell, 26 Dec 2026: choosing it is part of crafting the ship, a stage of its own, after Movement in the order since, with five variations to choose between, as the pictures and hums are): from the sheet's Wormhole effect the storyteller chooses, from code's lists, how every wormhole opens for this ship, a colour its tunnels lean to, how they rush, twist and wind, what's always in them, and what the hum does on the way; each wormhole's own roll stays under it. The captain's words stay as written, with what the game made of them shown beside them. The storyteller reads the words once; code's dice vary what that reading leaves open into five; the storyteller says of each, in a line, how it shows the words. Each is shown as a small tunnel, moving. The first is picked for the player, and the one pointed at or picked shows large where the ship is; none is read in flight, and a ship whose takes couldn't be made flies plain wormholes (Russell, 26 Dec 2026).
8. **Crew** (Russell, 25 Dec 2026): the three heads of department who talk in the ship's channel beside its AI, from the sheet's Crew line ("The ship's channel", above).

- **The storyteller chooses first, in every stage** (Russell, 26 Dec 2026: "I like the 'AI chooses then you can tweak' thing: we should do this for all stages, even if it's just picking an engine colour"): as a stage opens its controls are set from the ship's words, greyed out till they are, and then they're the player's to change; what the player's changed is never chosen over (rule 4), and the storyteller only picks on code's own lists and dials (rule 3). The engines are chosen from the sheet's How it travels too (Russell, 26 Dec, agreed for all three first choices; measured 27 Dec and kept for the engines alone).
- **Crafting as one flow** (Russell, 26 Dec 2026, the crafting review; built 26 Dec):
  - A new game opens on a random ship written from code's dice, the player's to change, with one button for another; the six ready-written ships and Clear all go.
  - The words come first, then the crafting stages, with the ship's page filling in as each is done; the words can be changed at any time, and only what was made from the changed words is made again.
  - Every stage is done, in order, before launch: Shape only when the 3D shape's finished, a minute or so ("you need the proper shape of your ship before you can customise it properly"; never making the player wait is about the game once it starts, and crafting a ship first can take a little longer), so a ship always flies whole; nothing is made for it after launch (no older journeys are kept). A ship whose maker fails in the yard flies without that thing.
  - In Hum, Movement and Wormhole the first take is picked for the player.
  - The wormhole and the way of travelling are previewed large, one at a time, where the ship is: the take pointed at or picked.

**First cut, replaced 26 Dec** (what was decided first, kept as the record):

- **Look** (Russell, 24 Dec 2026: a step of its own, as a look can make a spaceship shiny or an organic one grimy): a finish (as painted, gloss, chrome, brushed metal, matte), a wear (clean, worn, grimy, rusted, scorched, overgrown) and a glow (from within, pulsing, an aura, glowing seams, a shimmer, embers), all drawn by code from the model's own colours, picked while the shape's still made.
- **How it moves** (Russell, 24 Dec 2026: a step of its own): how it flies (steady, graceful, heavy, nimble, swims), its engines' glow (a colour, or none) and its lights (none, running lights, a beacon), all code's, shown in the yard and flown in space.
- **Facing and engines** (Russell, 25 Dec 2026; part of the How it moves step): the player chooses which way their ship faces and where its engines sit, in the yard once its shape's made; the game's guess from the picture is only where that starts. Theirs once chosen, like the rest of the sheet (rule 4). (Now the Engines stage's sliders, above.)

- **The screen** (Russell, 24 Dec 2026): the name and the player's own words come first, then the stages run in a strip under the ship, with the sheet and keynote open to change throughout. The sheet stays typed by hand in this first yard; the AI reading the words into it comes after. One exception (Russell, 25 Dec 2026): **A random ship** (now what every new game opens on, with **Another ship** for a different one; first it sat beside the ready-written ships to start from). Code rolls what it's made of (a shape, what it's built of in two colours, a temperament, an oddity, the letter its name begins with; and since, who's aboard, what's seen on its way, the way it moves and that sight's colour) and the 9B writes one ship of them, name, description, sheet and keynote, into the fields; all the player's to change, and theirs once kept (rule 4). It asks first if it would replace words the player typed, and never writes over words typed while it was being written.
- **Never waiting** (rule 2): until the first picture comes (about 20 s the first time, while Klein loads) the ship shows as a plain outline; while the whole shape's made (about a minute) the picked picture shows; while the pictures are painted the player fills in the sheet and keynote; launch waits for the whole shape, the Shape stage counting down, so the journey always starts with the whole ship (Russell, 26 Dec 2026: crafting a ship can take a little longer; never waiting is about the game once it starts).
- **Facts stay with code** (rule 3): how big the made ship is, and where its back is, code measures from the model itself.

**Animation, simple first:**
- **By code, on any made model:** engines at the ship's back (found by measuring the mesh, not guessed: an exhaust plume, sparks and a glow, growing with thrust), a hover, banking into turns, flashing lights, a shimmer on the hull (built, 24 Dec, as the how-it-moves and look steps); flashing lights and drones the player places by clicking the hull (later: the movement step places its lights by measuring the mesh first).
- The wormhole effect: a ship's take tints and shapes each wormhole's own tunnel (a colour of its own pulled in, its speed, its twist, one effect of its own) and never replaces it, so wormholes stay told apart (Russell, 25 Dec 2026).
- Later: moving parts (a ring that spins, a dish that turns). The pipeline makes one solid mesh, so this needs a model that makes a mesh in parts or splits one (PartCrafter, Hunyuan3D-Part): a try-out on this card first, measured, not planned round.

**Refits.** What happens on a voyage changes the ship: a scar, a new part, a passenger, often as a resonance that shows. At most one rebuild (a new picture and model) per port. Later, now the whole loop's played (Russell, 25 Dec 2026).

**The sheet is typed, not read** (27 Dec 2026, in the docs review, with golden rule 4 reworded): the first plan had the AI read the player's description into the sheet for them to correct. It was never built; the player types each line, and the random ship fills them to start from.

**The ship's AI is one of the voices aboard** (Russell, 27 Dec 2026, the second tuning round): on the channel it speaks to the captain and the crew in its own personality, and never describes the scene.

## The systems

Code rolls the dice and the AI makes sense of the result. Small models repeat themselves, so code picks the star type, the number of planets and a couple of odd ingredients. The AI never picks from nothing. In the first build (25 Dec 2026) code also rolls the system's mood, each planet's kind (from how warm its orbit is) and any life, which planets earn a name of their own (the rest are numbered after the star, "Velora III"), up to two extras by the planets, and the sound each name begins with (the 9B alone gave two stars called Cinder in five systems). The system takes its star's name. Its words are written while the player flies, stand-in names showing till they come. A system found through a Resonance wormhole is the exception (26 Dec 2026): its names are the captain's to give, code's labels showing till then.

**Its places painted** (Russell, 25 Dec 2026): each place's picture prompt is written by the 9B, but inside code's rules: the kind is code's (a gas giant, a rocky world, an earth-like one) and code's frame keeps it that thing, never "a photo of a cat". Giants in space aren't painted: a shader draws their bands in the colours their words give. Everything with a Here page gets a painted picture on it, giants too (Russell, 25 Dec 2026). The Here page, like the Ship panel, says what a place is, its kind, and shows its picture. Later, the extras show in space as their cut-out picture, then their 3D shape once it's made in flight. A planet should look like a planet of its kind (blue and green with clouds, a red rocky world). Decided from a try-out sheet (Russell, 25 Dec 2026): Klein paints each rocky, earth-like or icy world as one whole-planet map (the globe unwrapped), wrapped once round its sphere so every side differs, its edges blended, and a shader lights it from the star with a soft day/night edge, an atmosphere's glow where it has one, and clouds drifting on earth-like worlds; giants are bands by shader alone. An earth-like map must be an alien world: asked for "a world map", Klein painted Earth's own continents.

Each layer is told about the ones before:

1. **Star:** name, type, look; sometimes two
2. **Sky:** what's seen far off, from the star and a mood (below)
3. **Theme:** the music, from the star and a mood
4. **Planets:** type, any life, look, sometimes a special name
5. **Extras:** things made or left near the planets (moons, asteroid belts and comets: *later*), each one of about sixteen kinds code rolls by weight: a station, ship, wreck, obelisk, beacon, shipyard, mining rig, relay satellite, mirror array, research outpost, ship graveyard, alien artefact, seed vault, solar sail, lighthouse or monastery (Russell, 25 Dec 2026: three kinds was too few to tell systems apart)
6. **Situation:** what's gone wrong, using what's already there
7. **Parts of the theme:** which places hold them, and what brings each one back

> *Example.* A dim red star. An ocean world whose creatures sing. An obelisk in orbit. The singing stopped when the obelisk arrived, and till it's put right the system's a dead end.

What's made is kept. Go back and it's the same place, with the same tune.

**The sky.** What's seen at a distance, around every system:

- **Far off, all round:** background stars coloured by temperature, a few bright; the galaxy's band, a glowing strip with dark dust lanes; nebulae (glowing red gas, blue lit dust, dark clouds that blot out the stars behind, small rings left by dying stars); star clusters; other galaxies as faint smudges.
- **In the system, at a distance:** a second sun in a binary; planets as bright points, some with rings; comets, their tails pointing away from the star; the asteroid belt as a faint band, and a dust glow along the plane the planets orbit in.
- **Rare, a system's headline:** a pulsar flashing on a steady beat (its radio signal, as sound, really is a rhythm: a system whose broken music has a heartbeat); a black hole, with a glowing disc and the stars around it bent; a supernova's glowing threads, or a star about to go; and near a wormhole, its light and the next system's star.

It's brighter than real space (decided 23 Dec 2026), which by eye is nearly black, but holds only real kinds of thing: worth looking at, still believable, and something definite for the AI to describe. It's all one galaxy: its band lies the same way from every system, shifted a little by where the system is on the map, so the player has a sense of direction.

Code rolls what's in the sky: how thick the stars are, where the band lies, none to two nebulae, perhaps a cluster or a galaxy, and now and then a rare object. The AI names it and sets its colours and shape from the star and the mood. It's drawn by a shader from those settings, as the wormhole effect is, so a sky costs almost nothing, never needs the card, and is there the moment you arrive. A rare object is one of the system's odd ingredients: it can be what the situation is about, not just scenery.

**The map** belongs to code: how many wormholes a system has, which are dead ends, and which loop back to somewhere known.

**The galaxy is made as it's discovered** (Russell, 23 Dec 2026). Nothing exists until a wormhole leads to it, and each new game has its own seed, so every play is a different galaxy. Within one game, what's been made is kept for good.

## Situations

You type what you try. The AI judges how well it fits the ship sheet and the facts of the system (good, fair or poor); code rolls the outcome, with odds set by that judgement: it works, it works at a cost, or it goes wrong. Then the AI tells what happened (decided 23 Dec 2026: the dice stay code's, a good idea can still go wrong, and a small model picking its own outcome tends to pick success). A whaler with whale-song pipes has different options from a nervous racing yacht, and by the fifth system each journey's ship has resonances no other has.

- **One trouble a system, one part heard, two places** (Russell, 25 Dec 2026): code rolls the system's trouble, which part of the theme is heard from arriving, and which two of its places hold the other two; each place is a small situation, and each won (or soured) brings its part back.
- **A few back and forths a place** (Russell, 25 Dec 2026): a place is put right once three tries have helped; after six tries its part comes back anyway, sour.
- **Every situation has a goal** (Russell, 25 Dec 2026): a place's trouble is a thing to fix, never only what's going on. Code rolls what's at fault there; the words model writes the problem and a one-line goal, always in view while dealing with it.
- **The storyteller invents the trouble** (Russell, 25 Dec 2026; built and measured 26 Dec 2026): what's at fault at each place is made up by the storyteller from two words code's dice roll and what's there, in place of code's lists; an answer that's no use (too long, about one in four) and the lists' trouble is used instead. Where the trouble is, how a try goes and what's solved stay code's (rule 3).
- **Code keeps the facts:** damage, passengers, what's solved, which parts of the theme are back. The AI judges and narrates; it doesn't do the bookkeeping.
- **Never stuck.** If things go badly the part still comes back, but sour. The way opens, and the log remembers how.

## Music and sound

**The lore.** Sound can't cross space, but the strings run through space itself, so the hull feels them. A wormhole is where two systems' chords meet, and a system's whole theme rings out a new one.

**Themes**
- **Each theme is made a part at a time** (decided 25 Dec 2026, Russell: "three clear parts that play well together"): the music model makes the low part from the theme's words, then the others one by one onto what's there (ACE-Step 1.5's lego, on its base model), so every part is its own track. **Code makes the puzzle:** it takes parts away and brings them back one at a time, and sets each part's level, so every part is noticed, there or not. The model is never asked to hide a clue. Splitting one finished theme was tried first (24 to 25 Dec: filters, then Demucs stems, then asking for three layers) and dropped: the model balances its own mix, so some parts came out nearly empty.
- **Made while you fly** (25 Dec 2026): a system's theme is made once its words are written, before its pictures, and kept with the journey, so going back plays the same tune. A lost part is silent, a part back plays at code's level, a sour one out of tune. A new system's music comes a little after you arrive.
- **The ship's own theme inside each system's music:** dropped (Russell, 26 Dec 2026; wanted but not essential, 24 Dec).
- (Dropped, Russell, 26 Dec 2026: the next system's theme leaking through near a wormhole, to choose by ear. So are costs the storyteller invents. The ship has no spoken voice planned: its AI is to behave, on the channel and when a trouble's dealt with, as the personality written for it says.)

**The hum.** Each ship's own is a real sound made by the music model from the Hum written on its sheet, word for word (or the ship's description where that's empty), so whatever the player writes can be tried for (Russell, 25 Dec 2026, after a hum steered by code's word lists couldn't say "a low bubble-popping pop-pop sound"). It's chosen in the yard, a stage of making the ship (Russell, 25 Dec 2026): five to hear and choose between, as its pictures are, the first picked till the player picks; none made, it flies on the plain hum (26 Dec 2026: nothing's made for a ship after launch). It loops, its end blended into its start. Until a ship has its own, and on the title screen, a generic hum plays, made by code from a few layered tones so it never loops audibly (Russell, 24 Dec 2026). The hum rises with speed, strains near a wormhole and stutters when the ship's damaged. It has its own level in the options, and every sound goes quiet while the window's behind another, as in KTBT and WAISAD.

**Silence.** Everything heard comes from inside the ship: hum, creaks, radio, the strings. Outside, even something huge breaking apart makes no sound.

**Seen as well as heard.** Strings on the ship's console light up and settle as parts return, so nobody has to rely on hearing.

## The captain's log

- One entry per jump, written by the ship in its own voice, with its own opinion of your decisions. Built (25 Dec 2026): the entry's about the system just left, from code's facts of the stay; the ship never calls the captain he or she.
- A picture and the system's theme with each entry, so a voyage reads as a short book and plays as an album.
- Published as a web page the player can share.
- **Later: the page carries the ship.** A friend loads it, and your ship turns up in their galaxy, already modelled and with its memories. Just an idea for later, not planned (Russell, 24 Dec 2026); when it comes, someone else's words would be shown and fed to the AI, so how they're kept safe is decided then.

## Hiding the work

| Stage | What the player sees | What the card does |
|---|---|---|
| Yard | Choosing pictures and a look; filling in the sheet and keynote | Paints, then shapes |
| Jump | The wormhole tunnel, the ship's lines | Writes the log and the system, then paints |
| Flight | Travel (the ship's remarks, written ahead, later) | Finishes models |
| Situation | Talking and deciding | The storyteller only |
| Autopilot home | Known systems going by | Finishes anything left over |

**What's built and what's building is always plain to see** (Russell, 25 Dec 2026): what's being made now and for how long, what of a system is still to come, a placeholder where a picture will be.

**A placeholder, and how long.** Where something's still being made, a placeholder shows and the game says what's being made and for how long (golden rule 2, reworded 26 Dec 2026 in the docs review: the first plan, a thing coming closer as a dot, a flat picture, a rough shape and then the whole model, was never built, and the rough shape was taken out).

What things cost, timed on the PC it's built on (an RTX 3080 Ti, 12 GB; 24 Dec 2026, `llm-tuning.md`), with the models already loaded:

| Thing | Made as | Time |
|---|---|---|
| Sky | A shader, from settings the AI chooses | Almost nothing |
| Star, planet, moon | A sphere with a painted surface | About 1.3 s |
| Asteroid belt | A few rocks, reused | Almost nothing |
| Station or ship | Picture, then 3D model | About 3 s for its picture, 45 s whole (the quick rough shape timed then was taken out) |
| Theme | Music model | 15 to 28 s for 45 s of music, in three parts |

One jump's making at the dice's most (7 planets, 2 ships) took 37.6 s, with the storyteller, painter and quick shaper all kept loaded (the quick shaper since taken out); they now take turns, so it's longer in the game. Russell judges in play whether it's too long (25 Dec 2026); there's no set limit.

**The budget to start with:** none to two extras per system, and none to two wormholes on, with one more found when it's put right.

## Technology

- **Engine:** Godot, GDScript.
- **Storyteller:** `qwen3.5:9b` through Ollama, untrained.
- **Pictures and models:** FLUX.2 Klein, then TRELLIS.2 (TripoSR's quick rough shape was tried and taken out, 24 Dec: a stand-in that then changes is a distraction when you're crafting your ship; the picked picture shows while TRELLIS.2 works).
- **Music:** ACE-Step 1.5 (MIT licence), its own code and base model (lego makes each part its own track). Tried 25 Dec 2026.
- **No voice** (Russell, 26 Dec 2026, confirmed in the docs review): the ship never speaks aloud and isn't spoken to, and the log isn't read aloud. Kokoro and whisper.cpp, once planned for it, aren't used.
- **Brought over from WAISAD:** the picture-to-3D pipeline, the fake AI for tests, logging everything.

## Rules to check changes against

The concept's seven rules (everything made has a budget; never make the player wait; code owns facts, dice and the map, AI owns words, looks and music; what the player wrote about their ship is always true; no training until the game is fun without it; test the riskiest part first; playing never calls a paid or online AI) are in [golden-rules.md](golden-rules.md), with three more from WAISAD.

## What's next and open questions

The order of the work and the questions still open are in [plan.md](plan.md): it holds what's left to do and decide. Decisions come back here.

**Make things first, tune later** (Russell, 25 Dec 2026, the whole loop played): the order of what's made next is the plan's.

## Later: a longer mystery

An idea to look at later, not planned (Russell, 24 Dec 2026): the systems' themes are pieces of one larger tune, and something is putting it out of tune. Looked at again once linked systems have been played.

## Later: a painting style of our own

An idea to look at later, not planned (Russell, 24 Dec 2026): train a small add-on (a LoRA) for the painter, so everything painted looks like it belongs to this game: ships, planets, stations and the log's pictures.

- **Not before the game is fun without it** (rule 5). The words in the prompt's frame are tried first, and the add-on has to beat them, measured on the same seeds.
- **A style, never a subject** (rule 4): it may change how things are painted (light, colour, brushwork), not what's painted. A cube, a needle or a whale still comes out as it was written, and if the player's words ask for a look of their own, theirs wins.
- **Pictures made into 3D models (ships, stations) may need to go without:** a painterly style that spoils the shape stays off them.
- **To settle then:** what the style is, which pictures teach it (ones we have the right to use), and when trying it stops (rule 9).

## Not now

Combat, trading, crew walking about inside the ship, landing on planets, playing with others live.
