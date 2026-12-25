extends RefCounted
# gdlint: disable=max-line-length
## A system's theme (concept: "Themes"): its music, made a part at a time so each part is its own track.
## Code rolls its makings from the system's mood (golden rule 3): its tempo, its key and its seed. The words
## model says only what plays each part (system_words.gd's "theme" layer), the melody's kind picked from the
## music model's own list; the composer (makers.gd's compose) makes the three parts, the low one first and the
## others onto it. Kept in the system, so it saves with the journey and the same tune plays on going back:
## sys["theme"] = {"bpm", "key", "seed", "words": {part: what plays it}, "track": the melody's kind,
## "files": {part: its sound}}. Which parts are heard is the trouble's (trouble.gd), never the theme's.

const SeededRng = preload("res://scripts/util/seeded_rng.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")

## How long a theme is, in seconds: it loops (golden rule 1: one theme a system, three parts, this long).
const SECONDS := 45
## Each mood's tempo, slowest to fastest in beats a minute, and how often it's in a minor key.
const MOODS := {
	"lonely": [60, 76, 0.8], "serene": [62, 80, 0.2], "mournful": [56, 70, 1.0], "tense": [112, 132, 0.9], "wondrous": [84, 104, 0.2],
	"eerie": [58, 74, 0.9], "hopeful": [88, 108, 0.0], "ancient": [64, 80, 0.6], "restless": [118, 138, 0.6], "stately": [72, 92, 0.3],
}
const NOTES := ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]
## The parts in the order they're made: the low one from words alone, the others each added onto what's there.
const ORDER := ["low", "high", "middle"]
## The music model's name for each part's track; the melody's is picked from MELODY by the words model.
const TRACKS := {"low": "bass", "high": "percussion"}
const MELODY := ["strings", "woodwinds", "brass", "synth", "keyboard", "guitar"]
## What plays each part when the words model hasn't said (no storyteller, or an empty answer): plain, by code.
const PLAIN := {"low": "deep double bass, slow and steady", "high": "soft hand drums and a shaker", "middle": "a clear flute, singing"}
const WORD_LIMIT := 90

const SYSTEM := "You pick the instruments for a star system's music in a space game. Code has already set its tempo, key and mood; you say only what plays each of its three parts, for a music model. Instruments and how they're played, nothing else: no voices or singing, no story, no place names. The three parts must be easy to tell apart by ear."


## Rolls a system's theme, if it has none: its tempo and key from its mood, and its seed.
static func roll(sys: Dictionary, galaxy_seed: int) -> void:
	if sys.has("theme"):
		return
	var rng := SeededRng.make(galaxy_seed, "system:%d/theme" % int(sys.get("index", 0)))
	var mood: Array = MOODS.get(str(sys.get("mood", "")), [70, 100, 0.5])
	var bpm := rng.randi_range(int(mood[0]), int(mood[1]))
	var note: String = NOTES[rng.randi_range(0, NOTES.size() - 1)]
	var minor := rng.randf() < float(mood[2])
	sys["theme"] = {"bpm": bpm, "key": "%s %s" % [note, "minor" if minor else "major"], "seed": rng.randi_range(1, 99999), "words": {}, "track": "", "files": {}}


## Whether the system's theme is made: all three parts' sounds kept and still there.
static func made(sys: Dictionary) -> bool:
	var files: Dictionary = sys.get("theme", {}).get("files", {})
	return Trouble.PARTS.all(func(part: String) -> bool: return FileAccess.file_exists(str(files.get(part, ""))))


## The question for the words model: what plays each part, told the star, the mood, the tempo and the key. {messages, schema}
static func question(sys: Dictionary, star_notes: String) -> Dictionary:
	var theme: Dictionary = sys["theme"]
	var asked := "The star: %s %s\nThe mood: %s. The music: %d beats a minute, in %s.\n\nSay what plays each part, fitting the star and the mood. Each answer is only an instrument and how it's played, under twelve words, with no label in front:\n- \"low\": the bass line. A deep, low-pitched instrument that can carry a bass line (a double bass, a tuba, a low organ, a bass synth and the like), and how it plays.\n- \"high\": the percussion. What's struck or shaken, and how.\n- \"melody_kind\": the family the lead melody's instrument belongs to: strings (bowed or plucked: violin, harp), woodwinds (flute, oboe, clarinet), brass (trumpet, horn), synth, keyboard (piano, organ, music box) or guitar.\n- \"melody\": the lead melody's one instrument, of that family, and how it plays.\nNo two systems should sound alike: pick instruments that suit this star, not the usual ones." % [
		star_notes, str(sys.get("words", {}).get("star", "")), str(sys.get("mood", "quiet")), int(theme["bpm"]), str(theme["key"])]
	var schema := {"title": "system theme", "type": "object", "required": ["low", "high", "melody_kind", "melody"], "properties": {
		"low": {"type": "string"}, "high": {"type": "string"}, "melody_kind": {"type": "string", "enum": MELODY}, "melody": {"type": "string"}}}
	return {"messages": [{"role": "system", "content": SYSTEM}, {"role": "user", "content": asked}], "schema": schema}


## The words model's answer kept: what plays each part (cut to a line), and the melody's kind if it's one of code's.
static func apply(sys: Dictionary, answer: Variant) -> void:
	if not (answer is Dictionary) or not sys.has("theme"):
		return
	var words := {}
	for part: String in Trouble.PARTS:
		var said := str(answer.get("melody" if part == "middle" else part, "")).strip_edges().replace("\n", " ").left(WORD_LIMIT)
		if said != "":
			words[part] = said
	sys["theme"]["words"] = words
	var kind := str(answer.get("melody_kind", ""))
	sys["theme"]["track"] = kind if kind in MELODY else ""


## What the composer's asked for this system: its parts in the order they're made, each with the music model's
## track and its words (the words model's, else code's plain ones), in the system's mood. out: the folder
## its sounds are kept in; name: what their files begin with.
static func ask(sys: Dictionary, out: String, name: String) -> Dictionary:
	var theme: Dictionary = sys["theme"]
	var mood := str(sys.get("mood", "quiet"))
	var words: Dictionary = theme.get("words", {})
	var melody := str(theme.get("track", ""))
	var parts := []
	for part: String in ORDER:
		var plays := str(words.get(part, PLAIN[part]))
		match part:
			"low":
				parts.append({"part": part, "track": TRACKS[part], "words": "solo bass line only: %s, %s, no other instruments, instrumental" % [plays, mood]})
			"high":
				parts.append({"part": part, "track": TRACKS[part], "words": "%s, %s" % [plays, mood]})
			_:
				parts.append({"part": part, "track": melody if melody in MELODY else "woodwinds", "words": "lead melody: %s, %s" % [plays, mood]})
	return {"out": out, "name": name, "seconds": SECONDS, "bpm": int(theme["bpm"]), "key": str(theme["key"]), "seed": int(theme["seed"]), "parts": parts}


## How loud each part plays now, 0 to 1, by the trouble's facts: a lost part silent, one that's back full, a sour one a little under.
static func levels(sys: Dictionary) -> Dictionary:
	var out := {}
	for part in sys.get("trouble", {}).get("parts", []):
		var state := str(part["state"])
		out[str(part["part"])] = 1.0 if state == "back" else (0.85 if state == "sour" else 0.0)
	return out


## The parts that play out of tune now: back, but sour.
static func sour(sys: Dictionary) -> Array:
	return sys.get("trouble", {}).get("parts", []).filter(func(p: Dictionary) -> bool: return str(p["state"]) == "sour").map(
		func(p: Dictionary) -> String: return str(p["part"]))
