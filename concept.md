# Concept: Sympathetic Strings

> The universe is made of strings, and every star system is a chord. Your ship is the instrument that can hear them.

Sympathetic strings are the ones on an instrument that nobody plays: they sound because others nearby are sounding.

## The pitch

You describe a spaceship and it's built for you: its looks, its voice, its character, what it's good at and what's wrong with it. Together you travel through wormholes into systems nobody has seen, made by AI as you jump. Each has its own music, and something there has broken it. Put it right and the way onward opens.

Your ship keeps the log. When you get home, the voyage becomes a web page you can share: the story, the pictures and the music.

**The ship is yours. The galaxy is the AI's.** All the AI runs on the player's own PC.

## Why it's shaped this way

It comes from what WAISAD ("When All Is Said and Done") showed. There, anything the player said had to be made, so there was no limit on what was wanted: things were named faster than the graphics card could make them. The models also had to share a full card, and training brought smaller and smaller gains.

So here:

- **A fixed amount to make.** Code decides how many things a system has. The queue always empties.
- **One heavy job at a time.** The game has stages, and each stage has the card to itself.
- **Small questions.** The AI is asked for one narrow thing at a time, never a whole world at once.

## The loop

1. **Arrive.** The system's theme plays, but it's thin and has parts missing.
2. **Look round.** Fly between the star, planets, moons, belts and stations.
3. **Find out what's going on,** and deal with it in your own words.
4. **The music comes back,** a part at a time.
5. **Find the wormhole.** With the theme whole, the wormhole resonates and you steer to it by ear.
6. **Jump.** The ship writes its log, and the next system is made.

You can autopilot back through any system you know. A trip out and back home is **one voyage, and one published log**. The ship and the map carry on into the next voyage.

## The ship

The player writes it in plain text, and that text is always kept as the original. The AI reads it once into a short **ship sheet**, which the player can correct. Everything later uses the sheet, so prompts stay small.

| On the sheet | Example |
|---|---|
| Looks | A converted whaler, patched copper and green glass |
| Personality and voice | Gloomy, fond of you, hums when nervous |
| Features, up to four, each with a drawback | A greenhouse, but it needs sunlight |
| Wormhole effect | Tears space like wet paper |
| Hum | Low, with a groan in it |

**The yard.** The painter makes four pictures, the player picks one, and it's made into a 3D model.

**Animation, simple first:**
- Flashing lights and drones, added by code on top of the model. The player clicks the hull to place them.
- The wormhole effect: one adjustable effect. The AI sets its colours, shape, rhythm and sound from the player's words.
- Later: moving parts. The pipeline makes one solid mesh, so a moving part has to be made as its own small model and attached.

**Refits.** What happens on a voyage changes the ship: a scar, a new part, a passenger. At most one rebuild per port.

## The systems

Code rolls the dice and the AI makes sense of the result. Small models repeat themselves, so code picks the star type, the number of planets and a couple of odd ingredients. The AI never picks from nothing.

Each layer is told about the ones before:

1. **Star:** name, type, look
2. **Theme:** the music, from the star and a mood
3. **Planets:** type, any life, look, sometimes a special name
4. **Extras:** moons, asteroid belts, stations, obelisks, other ships
5. **Situation:** what's gone wrong, using what's already there
6. **Parts of the theme:** which places hold them, and what brings each one back

> *Example.* A dim red star. An ocean world whose creatures sing. An obelisk in orbit. The singing stopped when the obelisk arrived, and without it the wormhole is shut.

What's made is kept. Go back and it's the same place, with the same tune.

**The map** belongs to code: how many wormholes a system has, which are dead ends, and which loop back to somewhere known.

## Situations

You type or say what you try. The AI judges it against the ship sheet and the facts of the system, and picks from a few outcomes: it works, it works at a cost, or it goes wrong. Then it tells what happened. A whaler with a greenhouse has different options from a nervous racing yacht.

- **Code keeps the facts:** damage, passengers, what's solved, which parts of the theme are back. The AI chooses and narrates; it doesn't do the bookkeeping.
- **Never stuck.** If things go badly the part still comes back, but sour. The way opens, and the log remembers how.

## Music and sound

**The lore.** Sound can't cross space, but the strings run through space itself, so the hull feels them. A wormhole is where two systems' chords meet, and the wormhole generator opens it by playing the right tune.

**Themes**
- The music model makes one complete theme for each system. **Code makes the puzzle:** it splits the theme into low, middle and high parts and brings them back one at a time. The model is never asked to hide a clue.
- Near a wormhole, **the next system's theme leaks through**. With two wormholes, you choose by what you hear.
- So a system's star, mood and theme are settled before you go there, and the rest is written to match when you jump.

**The hum.** Made by code from a few layered tones, so it never loops audibly. It rises with speed, strains near a wormhole and stutters when the ship's damaged.

**Silence.** Everything heard comes from inside the ship: hum, creaks, radio, its voice, the strings. Outside, even something huge breaking apart makes no sound.

**Seen as well as heard.** Strings on the ship's console light up and settle as parts return, so nobody has to rely on hearing.

## The captain's log

- One entry per jump, written by the ship in its own voice, with its own opinion of your decisions.
- A picture and the system's theme with each entry, so a voyage reads as a short book and plays as an album.
- Published as a web page the player can share.
- **Later: the page carries the ship.** A friend loads it, and your ship turns up in their galaxy, already modelled and with its memories.

## Hiding the work

| Stage | What the player sees | What the card does |
|---|---|---|
| Yard | Choosing pictures, watching the build | Reads the text, then paints, then shapes |
| Jump | The wormhole, the ship reading its log aloud | Writes the log and the system, then paints, then makes the themes behind the new wormholes |
| Flight | Travel, the ship's remarks (written ahead) | Finishes models |
| Situation | Talking and deciding | The storyteller only |
| Autopilot home | Known systems going by | Finishes anything left over |

**Distance matches making time.** Something still being made is further away: first a dot, then a flat picture, then a rough shape, then the whole model as you dock.

What things cost, from WAISAD's timings on a 12 GB card:

| Thing | Made as | Time |
|---|---|---|
| Star, planet, moon | A sphere with a painted surface | About 5 s |
| Asteroid belt | A few rocks, reused | Almost nothing |
| Station or ship | Picture, then 3D model | About 6 s rough, 40 to 100 s whole |
| Theme | Music model | Not measured yet; expected in seconds |

**The budget to start with:** one or two stations or ships per system, and one or two new wormholes.

## Technology

- **Engine:** Godot, GDScript.
- **Storyteller:** `qwen3.5:9b` through Ollama, untrained.
- **Pictures and models:** FLUX.2 Klein, TripoSR, then TRELLIS.2.
- **Music:** ACE-Step 1.5 (MIT licence), through ComfyUI. To be tried.
- **Voice:** Kokoro on the processor, so the ship can talk while the card is busy. whisper.cpp for speaking to it.
- **Brought over from WAISAD:** the picture-to-3D pipeline, the storybook, voice, the fake AI for tests, logging everything, the dashboard.

## Rules to check changes against

1. **Everything made has a budget.** If a queue can grow for ever, the design's wrong.
2. **Never make the player wait.** Hide the work in the jump, the distance or the ship's voice.
3. **Code owns facts, dice and the map. AI owns words, looks and music.**
4. **What the player wrote about their ship is always true.**
5. **No training until the game is fun without it.**
6. **Test the riskiest part first,** in the cheapest form, with a stopping point set before starting.
7. **Playing never calls a paid or online AI.**

## First proofs, in order

Each is cheap, and each could change the plan.

1. **Twenty systems, in text.** The 9B writes 20, all layers, and they're read in one go. *Passes if they feel different from each other and a few make you want to visit.* One evening.
2. **Three linked systems, played in text.** One ready-written ship, a situation in each, a log entry per jump. *Passes if you want a fourth.* Two evenings; if it's dull after that, rethink before drawing anything.
3. **Ten themes by ear.** Made from ten of the systems, then matched back to them. In the same test, split some into parts and bring them back. *Passes if most can be matched and the return of a part feels good.*
4. **The first thing to look at:** the yard, one jump, one system. Then stars, planets, stations and events, in that order.

## Open questions

- How much flying does the player do: steering, or choosing where to go?
- What does the ship do when it disagrees with you?
- Is there a longer mystery? One idea: the themes are fragments of a larger piece that something is putting out of tune.
- Can the ship's own theme be heard inside each system's music?
- Can ACE-Step's themes loop cleanly, and survive being split into parts?
- Does changing models between stages (20 to 30 s to load, in WAISAD) fit inside a jump and an approach?
- When a friend's ship visits, how is its text kept safe to show and to feed to the AI?

## Not now

Combat, trading, crew walking about inside the ship, landing on planets, playing with others live.
