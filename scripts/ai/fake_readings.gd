extends RefCounted
## The fake words model's answers to the game's own questions (fake_words.gd asks here after a test's
## scripted replies and answers): plain readings in code, the same words always the same answer,
## enough to play and test the flow with. Not meant to be good at reading; the real model is. The
## blocks: colour words set the hull and trim, size words push the numbers; then as read, leaner, heavier.

const Blocks = preload("res://scripts/ship/blocks.gd")

## Colour words a description might use, and what they'd paint.
const COLOURS := {
	"copper": "#b87333", "brass": "#b5a642", "gold": "#d4af37", "silver": "#c0c0c8", "steel": "#8a9099", "grey": "#9ea3ad",
	"gray": "#9ea3ad", "black": "#2a2a30", "white": "#e8e8ec", "red": "#a83232", "crimson": "#9e1b32", "orange": "#d9772b",
	"yellow": "#d8c040", "green": "#3f8f5a", "teal": "#2f8f8a", "blue": "#3a64a8", "navy": "#26365e", "purple": "#6a4a9a",
	"violet": "#7a52b0", "rust": "#8b4a2b", "bronze": "#8c6a3a", "wood": "#7a5534", "glass": "#7fb8c8", "bone": "#ddd6c0",
}
## Words that say something about its size or build, and which way they push the numbers.
const SHAPES := {
	"long": {"length": 1.2}, "huge": {"length": 1.6, "bulk": 0.3}, "big": {"length": 1.0, "bulk": 0.2}, "large": {"length": 1.0, "bulk": 0.2},
	"small": {"length": -0.8, "bulk": -0.1}, "tiny": {"length": -1.0, "bulk": -0.2}, "little": {"length": -0.6}, "sleek": {"bulk": -0.25, "span": 0.4},
	"slim": {"bulk": -0.3}, "fat": {"bulk": 0.4}, "heavy": {"bulk": 0.3, "engines": 1}, "old": {"bulk": 0.1}, "fast": {"engines": 1, "span": 0.3},
	"racing": {"engines": 1, "bulk": -0.2, "span": 0.5}, "hauler": {"length": 1.4, "bulk": 0.4, "engines": 1}, "whaler": {"length": 1.0, "bulk": 0.3},
	"wide": {"span": 1.2}, "wings": {"span": 0.6}, "stubby": {"span": -0.8},
}


## The answer to a question by its title, or null if there's no reading for it here.
static func answer(title: String, messages: Array) -> Variant:
	var said := str(messages[-1].get("content", "")) if not messages.is_empty() else ""
	match title:
		Blocks.TITLE:
			return blocks(said)
	return null


## Three layouts from the words: as read, leaner, heavier.
static func blocks(words: String) -> Dictionary:
	var lower := words.to_lower()
	var read := Blocks.DEFAULT.duplicate()
	var found := []
	for word in COLOURS:
		var at := lower.find(word)
		if at >= 0:
			found.append([at, COLOURS[word]])
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	if found.size() > 0:
		read["hull_colour"] = found[0][1]
	if found.size() > 1:
		read["trim_colour"] = found[1][1]
	for word in SHAPES:
		if lower.contains(word):
			var push: Dictionary = SHAPES[word]
			for key in push:
				read[key] = float(read[key]) + float(push[key])
	read["name"] = "As you described it"
	var lean := read.duplicate()
	lean["name"] = "Leaner and faster"
	lean["length"] = float(read["length"]) + 0.6
	lean["bulk"] = float(read["bulk"]) - 0.25
	lean["span"] = float(read["span"]) + 0.5
	var heavy := read.duplicate()
	heavy["name"] = "Heavier, built to last"
	heavy["bulk"] = float(read["bulk"]) + 0.3
	heavy["engines"] = int(read["engines"]) + 1
	heavy["span"] = float(read["span"]) - 0.4
	var out := []
	for layout: Dictionary in [read, lean, heavy]:
		out.append(_within(layout))
	return {"layouts": out}


## Kept inside the kit's ranges, as the schema asks of the real model.
static func _within(layout: Dictionary) -> Dictionary:
	var out := layout.duplicate()
	for key in Blocks.RANGES:
		var range_of: Dictionary = Blocks.RANGES[key]
		out[key] = clampf(float(out[key]), float(range_of["min"]), float(range_of["max"]))
	out["engines"] = int(roundf(float(out["engines"])))
	return out
