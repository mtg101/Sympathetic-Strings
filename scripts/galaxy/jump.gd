extends RefCounted
# gdlint: disable=max-line-length
## A wormhole jump (concept: "The jump, first build"): the next system made by code when a wormhole's first
## taken, at the blank its line led to on the galaxy map, its first wormhole leading back; and the line or two
## the ship says in the tunnel, in its own voice, written by the words model ahead (while still in the system
## it's leaving), kept in that system as "jump_lines". Wormholes are never locked: how many a system has, and the
## one found when it's put right, are galaxy.gd's.

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SeededRng = preload("res://scripts/util/seeded_rng.gd")

## How far a new system sits from the one its wormhole leads out of, on the galaxy map (where its blank was).
const DISTANCE := 120.0
## The tunnel's time: at least this, so it's seen; at most this, a safety stop if a model's stuck (Russell, 25
## Dec: try jumps first, the tunnel showing how long each takes; fitting them in 60 s comes after).
const LEAST_SECONDS := 6.0
const MOST_SECONDS := 180.0
## How often a wormhole has each of the newer effects (sparks, coils, flat sides), each rolled on its own.
const EFFECT_CHANCE := 0.4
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
	if bool(hole.get("found", false)):  # (through a Resonance wormhole: uncharted, the captain's to name)
		var others: Array = galaxy["systems"].values().filter(func(each: Dictionary) -> bool: return bool(each.get("uncharted", false)))
		Galaxy.uncharted(sys, others.size() + 1)
	var back: Dictionary = sys["wormholes"][0]
	back["to"] = str(from["id"])
	back["angle"] = angle + PI  # (its line on the galaxy map points home)
	hole["to"] = str(sys["id"])
	galaxy["systems"][str(sys["id"])] = sys
	galaxy["known"].append(str(sys["id"]))
	return str(sys["id"])


## How a wormhole's tunnel looks, rolled by code from the two systems it joins (Russell, 25 Dec: every tunnel
## was the same), so it's the same tunnel both ways: its light any colour round the wheel, its throat a colour
## near it, each touched by the star at that end; how fast it rushes, which way and how hard it twists, how fine its streaks, and rings;
## how far and how quickly it bends, the colour it shifts to along its length, and sparks, coils and flat sides, each there or not.
static func tunnel_look(galaxy: Dictionary, from: Dictionary, to: Dictionary) -> Dictionary:
	var ends := [str(from["id"]), str(to["id"])]
	ends.sort()
	var rng := SeededRng.make(int(galaxy.get("seed", 0)), "tunnel:%s-%s" % ends)
	var hue := rng.randf()  # (anywhere round the wheel: the stars' own colours are all pale, so alone they all looked blue-white)
	var light := Color.from_hsv(hue, rng.randf_range(0.55, 0.9), 1.0)
	var deep := Color.from_hsv(fposmod(hue + rng.randf_range(-0.35, 0.35), 1.0), rng.randf_range(0.4, 0.8), 1.0)
	var left := Galaxy.colour(str(from["star"]["colour"]))
	var ahead := Galaxy.colour(str(to["star"]["colour"]))
	return {
		"colour": light.lerp(left, 0.15),
		"throat": deep.lerp(ahead, 0.15),
		"speed": rng.randf_range(1.1, 2.6),
		"twist": rng.randf_range(0.1, 0.6) * (1.0 if rng.randf() < 0.5 else -1.0),
		"fineness": rng.randf_range(2.0, 6.0),
		"rings": rng.randf_range(0.0, 1.0) if rng.randf() < 0.5 else 0.0,
		# (A livelier tunnel, 25 Dec; rolled after the rest, so a wormhole known before keeps what it had.)
		"bend": rng.randf_range(0.05, 0.16),
		"bend_rate": rng.randf_range(0.25, 0.7),
		"bend_seed": rng.randf_range(0.0, 100.0),
		"shift_colour": Color.from_hsv(fposmod(hue + rng.randf_range(0.25, 0.75), 1.0), rng.randf_range(0.5, 0.9), 1.0),
		"shift": rng.randf_range(0.3, 0.9),
		"sparks": rng.randf_range(0.4, 1.0) if rng.randf() < EFFECT_CHANCE else 0.0,
		"coils": float(rng.randi_range(1, 4)) * (1.0 if rng.randf() < 0.5 else -1.0) if rng.randf() < EFFECT_CHANCE else 0.0,
		"sides": float(rng.randi_range(3, 8)) if rng.randf() < EFFECT_CHANCE else 0.0,
	}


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
