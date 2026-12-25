extends RefCounted
# gdlint: disable=max-line-length
## A wormhole jump (concept: "The jump, first build"): the next system made by code when a wormhole's first
## taken, at the blank its line led to on the galaxy map, its first wormhole leading back; and the line or two
## the ship says in the tunnel, in its own voice, written by the words model ahead (while still in the system
## it's leaving), kept in that system as "jump_lines". The wormholes are open from the start, a stand-in till
## the music's built.

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")

## How far a new system sits from the one its wormhole leads out of, on the galaxy map (where its blank was).
const DISTANCE := 120.0
## The tunnel's time: at least this, so it's seen; at most this, a safety stop if a model's stuck (Russell, 25
## Dec: try jumps first, the tunnel showing how long each takes; fitting them in 60 s comes after).
const LEAST_SECONDS := 6.0
const MOST_SECONDS := 180.0
## What the ship says if its own lines aren't written (the words model away): plain, in no voice.
const PLAIN_LINES := ["Into the wormhole."]
const ASK := "You are a spaceship, speaking to your captain as you plunge into a wormhole, leaving %s. Your name is %s. How you talk: %s. Say one or two short lines in your own voice, as you go through: no more than 20 words in all, nothing about where you'll come out (nobody knows)."


## Where a wormhole leads: its system's id, making the system first if the wormhole's never been taken
## (code's dice: rule 3). The galaxy's changed in place (the new system known, both wormholes linked).
static func through(galaxy: Dictionary, from: Dictionary, hole_id: String) -> String:
	var hole: Dictionary = from["wormholes"].filter(func(h: Dictionary) -> bool: return str(h["id"]) == hole_id)[0]
	if str(hole.get("to", "")) != "":
		return str(hole["to"])
	var index: int = galaxy["systems"].size()
	var angle := float(hole["angle"])
	var from_at := Vector2(float(from["at"][0]), float(from["at"][1]))
	var sys := Galaxy.system(int(galaxy["seed"]), index, "Unknown", from_at + Vector2(cos(angle), sin(angle)) * DISTANCE)
	var back: Dictionary = sys["wormholes"][0]
	back["to"] = str(from["id"])
	back["angle"] = angle + PI  # (its line on the galaxy map points home)
	hole["to"] = str(sys["id"])
	galaxy["systems"][str(sys["id"])] = sys
	galaxy["known"].append(str(sys["id"]))
	return str(sys["id"])


## The wormhole a jump comes out of: the one in the new system leading back to where it came from.
static func way_back(sys: Dictionary, from_id: String) -> String:
	for hole in sys["wormholes"]:
		if str(hole.get("to", "")) == from_id:
			return str(hole["id"])
	return str(sys["wormholes"][0]["id"])


## The question for the ship's lines as it leaves a system: {messages, schema}.
static func question(ship: Dictionary, sys: Dictionary) -> Dictionary:
	var voice := str(ship.get("sheet", {}).get("personality", "")).strip_edges()
	var called := str(ship.get("name", "")).strip_edges()
	var asked := ASK % [sys["name"], called if called != "" else "unknown", voice if voice != "" else "plainly, as a ship's computer would"]
	var schema := {"title": "jump lines", "type": "object", "required": ["lines"], "properties": {"lines": {"type": "array", "items": {"type": "string"}, "minItems": 1, "maxItems": 2}}}
	return {"messages": [{"role": "user", "content": asked}], "schema": schema}


## An answer's lines kept in the system it's leaving (one or two, each cut to a line).
static func keep_lines(sys: Dictionary, answer: Variant) -> void:
	var said: Array = []
	if answer is Dictionary:
		for line in answer.get("lines", []):
			var text := str(line).replace("\n", " ").strip_edges()
			if text != "":
				said.append(text.left(120))
	if not said.is_empty():
		sys["jump_lines"] = said.slice(0, 2)


## What the ship says leaving a system: its own lines, or the plain ones if they weren't written.
static func lines(sys: Dictionary) -> Array:
	var said: Array = sys.get("jump_lines", [])
	return said if not said.is_empty() else PLAIN_LINES
