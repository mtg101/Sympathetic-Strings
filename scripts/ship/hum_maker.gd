extends RefCounted
# gdlint: disable=max-line-length
## Each ship's own hum (concept: "The hum"; Russell, 25 Dec 2026): a real sound made by the music model from the
## captain's own Hum words, word for word in code's frame, as the ship's pictures are made from its description
## (golden rule 4: what's written is what's asked for; rule 3: the AI makes the sound, code the asking, the seed,
## the length and the level). Tried first with code's own hum steered by six word lists: it couldn't say what
## people write ("a low bubble-popping pop-pop sound"), and the music model's try-out could (llm-tuning.md).
## In the yard (hum_stage.gd) TAKES of them, a seed each, to hear and choose between; none picked, the system
## writer has one made as the journey starts (ASKS tries at most, rule 1), the generic hum playing till it's
## there and for good with no music model (rule 2). The sound loops: the music server blends its end into its
## start (tools/made/music_server.py, "loop_s").

## How many hums the yard offers, a seed each.
const TAKES := 5
## How many tries a journey's ship gets at a hum when none was picked in the yard.
const ASKS := 2
## How long a sound the music model's asked for (seconds: at 16 two hums in three came out pulsing on the beat,
## at 12 none of the same three did, 25 Dec 2026), and how much of its end is blended into its start to loop it;
## the music server cuts the model's soft start and dying end off first, so the loop is about 9 s.
const MADE := 12.0
const LOOP := 1.5
## Code's frame round the captain's words (tried: tools/hum_try.py).
const FRAME := "Spaceship engine hum, one continuous steady drone, ambient sound design, sound effect, no melody, no drums, no beat, no song. The hum: %s"


## What the hum's made from: the sheet's Hum as written; where that's empty, the ship's description.
static func words(ship: Dictionary) -> String:
	var said := str(ship.get("sheet", {}).get("hum", "")).strip_edges()
	return said if said != "" else str(ship.get("description", "")).strip_edges()


## Whether a journey's ship is still to be given a hum: none yet, and not tried for too often.
static func wanted(ship: Dictionary) -> bool:
	return str(ship.get("hum_file", "")) == "" and int(ship.get("hum_asks", 0)) < ASKS


## The ask for the composer (composer.gd's): one part, "hum", written to <folder>/<called>_hum.
static func ask(ship: Dictionary, folder: String, called: String, from_seed: int) -> Dictionary:
	return {"out": folder, "name": called, "seconds": MADE, "loop_s": LOOP, "bpm": 60, "key": "C minor", "seed": from_seed, "steps": 32,
		"parts": [{"part": "hum", "track": "synth", "words": FRAME % words(ship)}]}


## The seed of the one hum a ship's given in flight: its own, from its name and words.
static func own_seed(ship: Dictionary) -> int:
	return absi(hash(str(ship.get("name", "")) + words(ship))) % 100000
