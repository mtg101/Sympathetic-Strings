# Concept: Sympathetic Strings

> The universe is made of strings, and every star system is a chord. Your ship is the instrument that can hear them.

Sympathetic strings are the ones on an instrument that nobody plays: they sound because others nearby are sounding.

This page is the game in brief. Every decision as it was made, with its date and its reasons, is in [concept-details.md](concept-details.md), under matching headings.

## The pitch

You describe a spaceship and it's built for you: its looks, its character, its crew, what makes it special and what that costs. Together you travel through wormholes into systems nobody has seen, made by AI as you jump. Each has its own music, and something there has broken it. Put it right and the way onward opens.

Your ship keeps the log. When you get home, the voyage becomes a web page you can share: the story, the pictures and the music.

**The ship is yours. The galaxy is the AI's.** All the AI (a storyteller for the words, a painter, a 3D shaper and a composer) runs on the player's own PC.

## Why it's shaped this way

It comes from what WAISAD ("When All Is Said and Done") showed. There, anything the player said had to be made, so things were named faster than the graphics card could make them. So here:

- **A fixed amount to make.** Code decides how many things a system has. The queue always empties.
- **One heavy job at a time.** The models take turns on the card.
- **Small questions.** The AI is asked for one narrow thing at a time, never a whole world at once.

## The loop

1. **Arrive.** Only one part of the system's music (its theme, in three parts) is heard: something's wrong, and the trouble names two places to go.
2. **Look round.** Pick a place (the star, a planet, a station, a wormhole) and the ship flies itself there. There's no steering by hand, and nothing in space sits still.
3. **Deal with it in your own words** at each place. Each one put right brings back another part of the tune.
4. **The system put right,** the tune whole: a new wormhole rings open, and a resonance (something of that system, with an upside and a drawback) is left in the ship.
5. **Jump.** Wormholes are never locked. The ship writes its log, and the next system is made while you're in the tunnel.

A trip out and back home is one voyage and one published log; the ship and the map carry on into the next. (Turning for home and the published log aren't built yet.)

## The view and the maps

- **The view is your ship from outside,** to turn round and zoom, with a few ready-made camera views.
- **The system map** shows what's there; pick something and the ship flies to it.
- **The galaxy map** shows the systems you know and the wormholes joining them; a wormhole not yet taken leads to a blank.
- Both draw only what code already knows, so they cost nothing and are never wrong.

## Games, saves and options

A journey is one galaxy and its ship. The title screen lists your journeys: carry one on, start a new one, or delete one. The game saves itself, always, with everything that was made kept beside the save, so nothing is made twice. Esc pauses, with the options.

## The ship

**Its words.** The player writes the ship in plain text: a name, a description, and a short sheet where each line sets one thing in the game (its personality, its wormhole effect, its hum, how it travels, its crew), plus its keynote (the one thing that makes this ship, and its cost: below). Every field has a length limit. What the player wrote is always kept as written and is always true. A new game opens on a random ship, written from code's dice, to change or replace.

**The yard.** The ship is crafted from those words in stages, each offering a choice, all done in order before launch:

| Stage | What's made |
|---|---|
| Pictures | Five paintings from the description; pick one |
| Shape | The picked picture made into a whole 3D model |
| Look | Its finish, wear, glow and lights, on sliders |
| Engines | Their colour, style and place, and which way the ship faces |
| Hum | Five engine hums from the Hum line; pick one |
| Movement | How it holds itself, and five takes on how it travels |
| Wormhole | Five takes on how wormholes open and run for it |
| Crew | Three heads of department, each with a portrait |

The storyteller makes the first choice at each stage from the ship's words, and then it's the player's to change. Crafting may take its time; once the ship launches it's whole, and nothing more is made for it.

**Resonances.** What makes each journey's ship unlike any other's. The keynote is the first: the one thing that makes this ship, and its cost, in the player's own words. Each system put right offers more, worded by the AI from things of that system (three to pick from), each with an upside and a drawback. Six at most beside the keynote. When the player tries something, the AI weighs how well the ship's resonances fit; it never decides what one does.

**Found systems.** A wormhole rung open by a system put right is a Resonance wormhole. The system beyond it is uncharted: the captain names its star and places, and it offers five resonances, not three.

**The ship's channel.** The ship's AI and its three crew are always talking, in a panel on screen: about what's happening and about life aboard, each in their own manner. The captain reads it. The crew also help with a trouble: each offers an idea of their own, and one of them has a word on yours.

**When the ship disagrees** it says so in its own voice, does it anyway, and remembers it in the log.

## The systems

Code rolls the dice and the AI makes sense of the result: the star, the planets and their kinds, a few extras (stations, wrecks, obelisks and the like), the mood. The AI names and describes them, a layer at a time, each told about the ones before; it never picks from nothing. Places are painted from those words inside code's frame, so a gas giant stays a gas giant. The sky is a shader, set from the same words: brighter than real space, but only real kinds of thing.

The galaxy is made as it's discovered, different every journey. What's made is kept: go back and it's the same place, with the same tune.

> *Example.* A dim red star. An ocean world whose creatures sing. An obelisk in orbit. The singing stopped when the obelisk arrived.

## Situations

Each system has one trouble, at two of its places. You type what you try. The AI judges how well it fits your ship and the facts (good, fair or poor); code rolls the outcome, with odds set by that judgement; then the AI tells what happened. A good idea can still go wrong.

- **Every trouble has a goal,** always in view.
- **Code keeps the facts:** what's solved, what it cost, which parts of the theme are back.
- **Never stuck.** After enough tries the part comes back anyway, sour (out of tune), and the log remembers how.

## Music and sound

**The lore.** Sound can't cross space, but the strings run through space itself, so the hull feels them.

- **Each system's theme is made in three parts,** each its own track. Code makes the puzzle: it takes parts away and brings them back as places are put right. The model is never asked to hide a clue.
- **The hum** is each ship's own, made from the words the player wrote for it. It rises with speed and strains near a wormhole.
- **Silence outside.** Everything heard comes from inside the ship.
- **Seen as well as heard.** Three strings on the console show which parts are back.

## The captain's log

One entry per jump, written by the ship in its own voice, with its own opinion of your decisions, and a picture and the system's theme beside it. A voyage's log is to be published as a web page to share (not built yet).

## Hiding the work

Making takes time, so it's done where the player isn't waiting: while crafting the ship, in the wormhole tunnel, in flight. What's being made, and for how long, is always plain to see, with a placeholder where a picture will be. Whether a wait is too long is judged in play.

## Technology

- **Engine:** Godot, GDScript.
- **Storyteller:** `qwen3.5:9b` through Ollama, untrained.
- **Pictures and models:** FLUX.2 Klein paints; TRELLIS.2 makes the 3D model; both through ComfyUI.
- **Music:** ACE-Step 1.5.

Setup is in [toolchain.md](toolchain.md); how it's built, in [architecture.md](architecture.md).

## Rules to check changes against

The ten golden rules (everything made has a budget; never make the player wait once the game starts; code owns facts, dice and the map, AI owns words, looks and music; what the player wrote about their ship is always true; no training until the game is fun without it; and five more) are in [golden-rules.md](golden-rules.md).

## What's next and open questions

The order of the work and the questions still open are in [plan.md](plan.md). When a question's answered, the answer goes in [concept-details.md](concept-details.md), and here too if it changes the shape of the game.

## Later

Ideas, not planned (each in [concept-details.md](concept-details.md) or the plan's Later list): a ship that can refuse; refits that change the ship; crew who join and leave; resonances that grow or sour; a longer mystery running through the systems' themes; a painting style of the game's own.

## Not now

Combat, trading, crew walking about inside the ship, landing on planets, playing with others live.
