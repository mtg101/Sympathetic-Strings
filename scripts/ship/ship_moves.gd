extends RefCounted
# gdlint: disable=max-line-length
## How a made ship moves (concept: "The yard", how it moves; Russell, 24 Dec: a step of its own): how it
## flies (its hover, its banking into turns, a swimming sway), its engines' glow and its lights, all
## code's (golden rule 3), worn by made_ship.gd at the places it measures on the mesh. Kept in the save
## beside the look as one string, "flies,engines,lights".

## How it flies: its hover (height and speed), how far it banks into a turn and how quickly it gets
## there, and a sway nose to tail (swimming).
const FLIES := {
	"steady": {"words": "Steady", "hint": "A calm hover, a modest lean into turns.", "bob": 0.05, "bob_speed": 0.8, "bank": 0.25, "lean": 3.0, "sway": 0.0},
	"graceful": {"words": "Graceful", "hint": "A slow, wide hover; deep, unhurried banks.", "bob": 0.09, "bob_speed": 0.5, "bank": 0.55, "lean": 1.5, "sway": 0.0},
	"heavy": {"words": "Heavy", "hint": "Barely bobs, barely leans, slow to answer: a great weight underway.", "bob": 0.02, "bob_speed": 0.35, "bank": 0.1, "lean": 0.8, "sway": 0.0},
	"nimble": {"words": "Nimble", "hint": "A quick flutter of a hover; sharp, snappy banks.", "bob": 0.04, "bob_speed": 1.8, "bank": 0.7, "lean": 7.0, "sway": 0.0},
	"swims": {"words": "Swims", "hint": "Sways nose to tail as it goes, like something alive in water.", "bob": 0.07, "bob_speed": 0.6, "bank": 0.35, "lean": 2.0, "sway": 0.12},
}
## Its engines' glow, at the back it measures: a colour, or none (a ship that drifts or swims).
const ENGINES := {
	"blue": {"words": "Blue", "colour": Color(0.45, 0.75, 1.0)},
	"amber": {"words": "Amber", "colour": Color(1.0, 0.6, 0.2)},
	"green": {"words": "Green", "colour": Color(0.4, 1.0, 0.5)},
	"white": {"words": "White", "colour": Color(0.95, 0.95, 1.0)},
	"violet": {"words": "Violet", "colour": Color(0.75, 0.45, 1.0)},
	"none": {"words": "None", "colour": Color(0, 0, 0, 0)},
}
const ENGINES_HINT := "The glow at its back, brighter with thrust. None for a ship that drifts or swims."
## Its lights.
const LIGHTS := {
	"none": {"words": "None", "hint": "No lights of its own."},
	"running": {"words": "Running lights", "hint": "Red on its left, green on its right, at its widest points, blinking."},
	"beacon": {"words": "Beacon", "hint": "A slow amber pulse on its top."},
}
## How a ship moves till it's told otherwise.
const PLAIN := "steady,blue,none"


## How it moves, read from its string: {flies, engines, lights}, anything unknown as plain.
static func read(moves: String) -> Dictionary:
	var parts := moves.split(",")
	return {
		"flies": parts[0] if parts.size() > 0 and FLIES.has(parts[0]) else "steady",
		"engines": parts[1] if parts.size() > 1 and ENGINES.has(parts[1]) else "blue",
		"lights": parts[2] if parts.size() > 2 and LIGHTS.has(parts[2]) else "none",
	}


## How it moves, as kept in the save.
static func written(flies: String, engines: String, lights: String) -> String:
	return "%s,%s,%s" % [flies, engines, lights]
