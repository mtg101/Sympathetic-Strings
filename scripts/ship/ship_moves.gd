extends RefCounted
# gdlint: disable=max-line-length
## How a made ship moves (concept: "The yard", how it moves; Russell, 24 Dec: a step of its own): how it
## flies (its hover, its banking into turns, a swimming sway), its engines' glow and its lights, all
## code's (golden rule 3), worn by made_ship.gd at the places it measures on the mesh. Kept in the save
## beside the look as one string, "flies,engines,lights". And which way it faces and where its engines sit,
## the player's to choose (Russell, 25 Dec 2026: the game's guess from the picture is only where it starts),
## kept on the end of the same string when chosen: "flies,engines,lights,turn,across,up" (placed()).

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
## A turn of the ship about its up, each press (degrees), and a nudge of its engines' place (a share of its
## half-width or half-height).
const TURN_STEP := 45
const NUDGE := 0.25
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


## How it moves, as kept in the save. set: placed()'s, added only when the player's chosen something there.
static func written(flies: String, engines: String, lights: String, chosen := {}) -> String:
	var plain := "%s,%s,%s" % [flies, engines, lights]
	var turn := posmod(int(chosen.get("turn", 0)), 360)
	if turn == 0 and not chosen.get("placed", false):
		return plain
	if not chosen.get("placed", false):
		return "%s,%d,," % [plain, turn]
	return "%s,%d,%s,%s" % [plain, turn, _share(chosen.get("across", 0.0)), _share(chosen.get("up", 0.0))]


## The player's own facing and engine place, read from its string: {turn: degrees about its up, from how the
## game faced it; placed: whether they've put the engines somewhere; across, up: where, -1 to 1 across its width
## (left to right, seen from behind) and its height}. Nothing chosen: no turn, the engines where code measures
## its back.
static func placed(moves: String) -> Dictionary:
	var parts := moves.split(",")
	var turn := posmod(int(parts[3]), 360) if parts.size() > 3 and parts[3].is_valid_int() else 0
	var put := parts.size() > 5 and parts[4].is_valid_float() and parts[5].is_valid_float()
	return {"turn": turn, "placed": put,
		"across": clampf(float(parts[4]), -1.0, 1.0) if put else 0.0, "up": clampf(float(parts[5]), -1.0, 1.0) if put else 0.0}


static func _share(value: float) -> String:
	return str(snappedf(clampf(value, -1.0, 1.0), 0.01))
