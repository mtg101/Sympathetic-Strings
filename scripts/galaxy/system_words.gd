extends RefCounted
# gdlint: disable=max-line-length
## A system in words (concept: "The systems"): the words model names and describes what code's dice
## rolled (galaxy.gd), a layer at a time, each told the ones before: the star, the sky, the planets, how
## they're painted (the maps layer: a rocky world's surface for the painter, inside code's MAP_FRAME; a
## giant's three band colours, from code's palette), the extras. Code keeps every fact (golden rule 3): which planets there are, their kinds and life, which earn a
## name of their own, how many extras and what. The model gives only names and looks; a fact it adds is
## never read (an answer's planets are matched to code's by id, its unasked-for names dropped).
##
## Kept in the system itself, so it saves with the journey: its name and its places' names are changed in
## place (their stand-ins, "Home II", kept until a layer's words come), and the looks are kept by place id
## in sys["words"] ({"star", "sky", "p1", "x1", ..., "done": [layers written]}).
##
##   for layer in SystemWords.left(sys):
##       var q := SystemWords.question(sys, layer)            # {messages, schema}
##       var reply := await Game.makers.ask("system " + layer, q["messages"], q["schema"])
##       if reply["ok"]: SystemWords.apply(sys, layer, reply["data"])

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const SystemTheme = preload("res://scripts/galaxy/theme.gd")

## Then one layer per extra, "extra:x1" and on: each asked on its own (all together, their looks came out as
## fragments: llm-tuning.md, 25 Dec 2026). An older save's "extras" layer, done, counts for them all.
## "theme" is what plays each part of the system's music (theme.gd keeps it, in sys["theme"]): asked third, so it's told the star.
const LAYERS := ["star", "sky", "theme", "planets", "maps"]
## The colours a giant's bands are picked from (the model picks names; code holds the colours).
const BAND_COLOURS := {
	"cream": "efe3c4", "sand": "d9b98a", "ochre": "c48a3f", "rust": "a5502e", "brick": "8a3b2a", "chestnut": "6b3f2a",
	"amber": "e0a040", "gold": "e8c860", "olive": "8a8a4a", "teal": "3f8f8f", "turquoise": "5fc0c0", "sky": "8fc4e8",
	"cobalt": "3f62b0", "navy": "26355f", "lavender": "a89ac8", "violet": "6a4a9a", "rose": "c88a9a", "grey": "9a9a9a",
	"slate": "5a6470", "white": "f2f2ee",
}
## The painter's frame round the model's words for a rocky world's map: the globe unwrapped, an alien one
## (asked for "a world map", Klein painted Earth's own continents: llm-tuning.md, 25 Dec 2026).
const MAP_FRAME := "A flat top-down terrain texture filling the whole frame edge to edge, the surface of an alien %s seen straight down, unwrapped as an equirectangular map, evenly lit, no shadows: %s Its own coastlines and shapes, not Earth's. Only the ground: no planet, no sphere, no globe, no planet edge, no space, no stars, no text, no labels, no grid, no border."
## The painter's frame round a place's look for its Here picture: the thing whole, from a ship, in space;
## code says what it is (rule 3), the 9B's look the rest. (A rocky world shows its map instead.)
## Round 1 (25 Dec): "star" painted five-pointed stars, and "from a passing ship" painted a ship's bow in the
## foreground (llm-tuning.md); so a star is "a sun", and nothing's in front.
const PICTURE_FRAME := "A detailed painting of %s, seen whole in space, alone and centred in the frame against black space and faint stars, nothing in the foreground. %s No text, no letters, no signature, no labels, no border, no people."
## A star's colour by class, for its picture (code's astronomy, as CLASS_NOTES).
const STAR_COLOURS := {"O": "blue", "B": "blue-white", "A": "white", "F": "yellow-white", "G": "yellow", "K": "orange", "M": "deep red"}
const NAME_LIMIT := 30
const LOOK_LIMIT := 400

const SYSTEM := "You write the places in a space game, a few at a time. Code has already rolled every fact about this star system; you give only names and how things look. Never add, drop or change a fact: no planets, moons, ships, life or wonders beyond what you're told. Real kinds of things only, as an astronomer would expect them, made vivid. Everything is seen from space, from a ship passing by: there's no ground, horizon or sky overhead. The system's mood is %s: let it colour the words without saying the word itself, and never change a fact. Show each thing in its own words: don't repeat what's already been said, restate its kind, or start with 'From orbit'. Names are short and easy to say, each beginning with the sound it's given; never 'Prime', 'Nova', or numbers."


const INVENT := "You invent what has gone wrong in a star system, for a space game about putting broken music right. Code has rolled the system, where its lost music is held, and two words to start from; you make up the trouble. It must fit what's really there: no new planets, moons or stations. Plain, concrete things, each something a ship's captain could do something about. The system's mood is %s: let it colour the trouble without saying the word."


## The layers still to write, in order: the four, then one per extra.
static func left(sys: Dictionary) -> Array:
	var done: Array = sys.get("words", {}).get("done", [])
	var all := LAYERS.filter(func(layer: String) -> bool: return layer != "theme" or sys.has("theme"))
	if not done.has("extras"):
		all.append_array(sys.get("extras", []).map(func(e: Dictionary) -> String: return "extra:" + str(e["id"])))
	if sys.has("trouble"):
		if Trouble.to_invent(sys) and not done.has("trouble"):
			all.append("invent")  # (what's wrong, made up from code's dice and what's here, before it's worded)
		all.append("trouble")  # (last: what's wrong, told everything that's here)
	return all.filter(func(layer: String) -> bool: return layer == "invent" or not done.has(layer) or (layer == "trouble" and _trouble_stale(sys)))


## A trouble worded before its places had goals, and not yet tried: worded again (once), with them.
static func _trouble_stale(sys: Dictionary) -> bool:
	var parts: Array = sys.get("trouble", {}).get("parts", [])
	var untried := parts.all(func(p: Dictionary) -> bool: return (p["tries"] as Array).is_empty())
	return untried and Trouble.places(sys).any(func(id: String) -> bool: return not sys.get("words", {}).has("goal:" + id))


## Whether every layer's written.
static func written(sys: Dictionary) -> bool:
	return left(sys).is_empty()


## A place's look in words ("" not written yet): "star", "sky", or a place's id.
static func look(sys: Dictionary, id: String) -> String:
	return str(sys.get("words", {}).get(id, ""))


## The question for one layer, told the layers before it: {messages, schema}.
static func question(sys: Dictionary, layer: String) -> Dictionary:
	if layer == "theme":
		return SystemTheme.question(sys, str(Galaxy.CLASS_NOTES.get(str(sys["star"]["class"]), "")))
	if layer == "invent":
		return _invent_question(sys)
	var asked := ""
	var schema := {}
	if layer.begins_with("extra:"):
		asked = "Near its planets:\n%s\nName it (beginning with the sound given) and say in two or three sentences how it looks from a ship close by: its shape, size, colours and lights, and who made it, fitting what's already here." % _extra_line(_extra(sys, layer), sys)
		schema = _object("system extra", {"name": {"type": "string"}, "look": {"type": "string"}})
		if bool(sys.get("uncharted", false)):  # (uncharted: no names from the words model, the captain's to give)
			asked = "Near its planets:\n%s\nGive it no name: it's uncharted. Say in two or three sentences how it looks from a ship close by: its shape, size, colours and lights, and who made it, fitting what's already here." % _extra_line(_extra(sys, layer), sys)
			schema = _object("system extra", {"look": {"type": "string"}})
	match layer:
		"trouble":
			var held: Array = sys["trouble"]["parts"].filter(func(p: Dictionary) -> bool: return str(p["at"]) != "").map(func(p: Dictionary) -> String:
				return "- %s (%s): holds %s; at fault here: %s" % [p["at"], Galaxy.place(sys, str(p["at"])).get("name", p["at"]), Trouble.PART_NAMES[p["part"]], p.get("fault", "something broken")])
			asked = "Something's wrong in this system, and it has broken its music (code's dice: %s). Of its music's three parts only one's still heard (%s); two places each hold one of the others, now lost:\n%s\nSay in one or two sentences what's wrong, as a ship arriving would sense it, in \"trouble\". Then for each place, in \"wrong\", two sentences on the problem there, built on what's at fault: who or what it is, what it's doing, and how that keeps its part of the music lost. A problem with a cause, something there a captain can act on, never only a sound or a mood, and never solved yet. And in \"goal\", one short line beginning with a verb, saying what must be done to put it right, never how (\"Free the trapped singer from the ice\")." % [sys["trouble"]["kind"], Trouble.PART_NAMES[_heard(sys)], "\n".join(held)]
			var ids: Array = Trouble.places(sys)
			asked += " Give each place's trouble a title too, in \"title\": two to four words, like a chapter's name (\"The Drowned Relay\"), no place names."
			var item := {"type": "object", "required": ["id", "title", "wrong", "goal"], "properties": {"id": {"type": "string", "enum": ids}, "title": {"type": "string"}, "wrong": {"type": "string"}, "goal": {"type": "string"}}}
			schema = _object("system trouble", {"trouble": {"type": "string"}, "places": {"type": "array", "items": item, "minItems": ids.size(), "maxItems": ids.size()}})
		"star":
			asked = "The star: %s%s Name the star (the system takes its name; it begins with '%s'), and say in one or two sentences how it looks from a ship close by." % [Galaxy.CLASS_NOTES.get(str(sys["star"]["class"]), ""), _companion(sys), sys.get("sound", "")]
			schema = _object("system star", {"name": {"type": "string"}, "look": {"type": "string"}})
			if bool(sys.get("uncharted", false)):
				asked = "The star: %s%s It's uncharted: give it no name, and call it only \"the star\". Say in one or two sentences how it looks from a ship close by." % [Galaxy.CLASS_NOTES.get(str(sys["star"]["class"]), ""), _companion(sys)]
				schema = _object("system star", {"look": {"type": "string"}})
		"sky":
			asked = "What's seen far off, all round this system: %s. Nothing else is in the sky: no nebulae, moons or comets. In one or two sentences, how that far-off sky looks from here (the star's been described: leave it out)." % ", ".join(_sky(sys))
			schema = _object("system sky", {"look": {"type": "string"}})
		"planets":
			asked = "Its planets, nearest the star first:\n%s\nFor each, one sentence on how it looks from orbit. Give a name only to those marked 'a name of its own', beginning with the sound given; the others keep the names they have (leave their names empty, and call them nothing else)." % "\n".join(sys["planets"].map(_planet_line))
			schema = _list("system planets", "planets", sys["planets"])
		"maps":
			asked = "Its planets, to be painted:\n%s\nFor each rocky world, describe only its ground, as a painter would draw it on a flat map, in one or two sentences: its colours, its land, seas, ice, cracks or craters, and clouds if it has air; its coastlines its own, never Earth's, the Moon's or Mars's. Never the planet itself: not its shape (sphere, globe, marble, orb), not how it looks from space, not its light. For each giant, pick its three band colours from the list, palest first; leave its surface empty." % "\n".join(sys["planets"].map(func(b: Dictionary) -> String: return "- %s (%s): a %s" % [b["id"], b["name"], b["type"]]))
			var ids: Array = sys["planets"].map(func(b: Dictionary) -> String: return str(b["id"]))
			var colours := {"type": "array", "items": {"type": "string", "enum": BAND_COLOURS.keys()}, "minItems": 3, "maxItems": 3}
			var item := {"type": "object", "required": ["id", "surface", "colours"], "properties": {"id": {"type": "string", "enum": ids}, "surface": {"type": "string"}, "colours": colours}}
			schema = _object("system maps", {"maps": {"type": "array", "items": item, "minItems": ids.size(), "maxItems": ids.size()}})
	var so_far := _so_far(sys)
	var user := asked if so_far.is_empty() else "So far:\n%s\n\n%s" % ["\n".join(so_far), asked]
	return {"messages": [{"role": "system", "content": SYSTEM % str(sys.get("mood", "quiet"))}, {"role": "user", "content": user}], "schema": schema}


## The question that has the 9B invent a system's trouble (trouble.gd's invent): what's gone wrong and what's at
## fault at each place holding a lost part, from two words of code's dice and what's here. Code has already
## rolled where the parts are and keeps every fact; the lists' rolls stand if the answer's no use.
static func _invent_question(sys: Dictionary) -> Dictionary:
	var sparks: Array = sys["trouble"].get("sparks", Trouble.SPARKS.slice(0, 2))  # (rolled with the trouble: trouble.gd)
	var held: Array = sys["trouble"]["parts"].filter(func(p: Dictionary) -> bool: return str(p["at"]) != "").map(func(p: Dictionary) -> String:
		return "- %s: %s" % [p["at"], _what_is(sys, str(p["at"]))])
	var asked := ("Something has gone wrong in this star system and broken its music. Invent what, starting from two words rolled by dice: \"%s\" and \"%s\". "
		+ "Let them suggest it; they needn't appear. Use only what's in this system.\n\n"
		+ "In \"kind\": what's gone wrong, named in four to ten words: a thing with its description, not a sentence, beginning with \"a\", \"an\" or \"the\", no full stop. "
		+ "One cause, something a visiting ship and its captain could put right; never only a mood or a sound.\n\n"
		+ "Two places each hold a lost part of the music:\n%s\n"
		+ "For each, in \"fault\": the one thing there that must be dealt with, named in four to twelve words, not a sentence, beginning with \"a\", \"an\" or \"the\", no full stop. "
		+ "Something a captain can act on, part of what's gone wrong, fitting what that place is. The two are different sorts: "
		+ "one is someone or something that can answer back (a person, a crew, a creature, a mind in a machine), the other a machine or a thing. "
		+ "Not solved yet, and not how to solve it.") % [sparks[0], sparks[1], "\n".join(held)]
	var so_far := _so_far(sys)
	var ids: Array = Trouble.places(sys)
	var item := {"type": "object", "required": ["id", "fault"], "properties": {"id": {"type": "string", "enum": ids}, "fault": {"type": "string"}}}
	var schema := _object("trouble invented", {"kind": {"type": "string"}, "faults": {"type": "array", "items": item, "minItems": ids.size(), "maxItems": ids.size()}})
	var user := asked if so_far.is_empty() else "What's here:\n%s\n\n%s" % ["\n".join(so_far), asked]
	return {"messages": [{"role": "system", "content": INVENT % str(sys.get("mood", "quiet"))}, {"role": "user", "content": user}], "schema": schema}


## What a place is, in code's facts, for the storyteller ("Velora II, a small desert world with simple life").
static func _what_is(sys: Dictionary, id: String) -> String:
	var p := Galaxy.place(sys, id)
	for body in sys["planets"]:
		if str(body["id"]) == id:
			var life: String = {"none": "no life", "simple": "simple life", "complex": "complex life"}.get(str(body.get("life", "none")), "no life")
			return "%s, a %s with %s" % [p["name"], body.get("type", "rocky world"), life]
	for extra in sys.get("extras", []):
		if str(extra["id"]) == id:
			return "%s, a %s near %s" % [p["name"], extra.get("type", "station"), Galaxy.place(sys, str(extra.get("near", ""))).get("name", "a planet")]
	return "%s, the star" % p.get("name", "the star")


## A layer's answer put into the system: names where code asked for them, looks by place. Anything the
## answer adds that code didn't ask for (a planet that isn't there, a name not asked for) is dropped.
static func apply(sys: Dictionary, layer: String, answer: Variant) -> void:
	if not (answer is Dictionary):
		return
	if not sys.has("words"):
		sys["words"] = {"done": []}
	var words: Dictionary = sys["words"]
	if layer == "invent":
		Trouble.invent(sys, answer)  # (used or not, it's kept: never asked twice)
		return
	if layer.begins_with("extra:"):
		var extra := _extra(sys, layer)
		words[str(extra["id"])] = _clean(answer.get("look", ""), LOOK_LIMIT)
		var named := _clean(answer.get("name", ""), NAME_LIMIT)
		if named != "" and not bool(sys.get("uncharted", false)):
			extra["name"] = named
	match layer:
		"theme":
			SystemTheme.apply(sys, answer)
		"trouble":
			words["trouble"] = _clean(answer.get("trouble", ""), LOOK_LIMIT)
			for each in answer.get("places", []):
				if each is Dictionary and not Trouble.part_at(sys, str(each.get("id", ""))).is_empty():
					words["wrong:" + str(each["id"])] = _clean(each.get("wrong", ""), LOOK_LIMIT)
					words["goal:" + str(each["id"])] = _clean(each.get("goal", ""), 120)
					words["title:" + str(each["id"])] = _clean(each.get("title", ""), NAME_LIMIT + 10).trim_suffix(".")
		"star":
			var called := _clean(answer.get("name", ""), NAME_LIMIT)
			if called != "" and not bool(sys.get("uncharted", false)):
				sys["name"] = called
				_number_planets(sys)
			words["star"] = _clean(answer.get("look", ""), LOOK_LIMIT)
		"sky":
			words["sky"] = _clean(answer.get("look", ""), LOOK_LIMIT)
		"maps":
			var said := {}
			for each in answer.get("maps", []):
				if each is Dictionary:
					said[str(each.get("id", ""))] = each
			for body in sys["planets"]:
				var one: Dictionary = said.get(str(body["id"]), {})
				if giant(body):
					var picked: Array = (one.get("colours", []) as Array).filter(func(c: Variant) -> bool: return BAND_COLOURS.has(str(c)))
					words["bands:" + str(body["id"])] = picked.slice(0, 3) if picked.size() >= 3 else []
				else:
					words["surface:" + str(body["id"])] = _clean(one.get("surface", ""), LOOK_LIMIT)
		"planets":
			var said := {}
			for each in answer.get(layer, []):
				if each is Dictionary:
					said[str(each.get("id", ""))] = each
			for body in sys[layer]:
				var one: Dictionary = said.get(str(body["id"]), {})
				words[str(body["id"])] = _clean(one.get("look", ""), LOOK_LIMIT)
				var called := _clean(one.get("name", ""), NAME_LIMIT)
				if called != "" and bool(body.get("special", false)):
					body["name"] = called
	if not (words["done"] as Array).has(layer):
		words["done"].append(layer)


## The planets numbered after the star, "<star> III": all but those already given a name of their own.
static func _number_planets(sys: Dictionary) -> void:
	var named: bool = sys["words"]["done"].has("planets")
	var planets: Array = sys["planets"]
	for i in planets.size():
		var body: Dictionary = planets[i]
		if not (named and bool(body.get("special", false))) and not bool(body.get("named", false)):  # (never one the captain's named)
			body["name"] = "%s %s" % [sys["name"], Galaxy.ROMAN[i]]


## Whether a planet's a giant (drawn by shader, never painted).
static func giant(body: Dictionary) -> bool:
	return str(body.get("type", "")).contains("giant")


## The painter's prompt for a rocky world's map ("" if its surface isn't written yet).
static func map_prompt(sys: Dictionary, body: Dictionary) -> String:
	var surface := look(sys, "surface:" + str(body["id"]))
	return "" if surface == "" or giant(body) else MAP_FRAME % [body.get("type", "planet"), surface]


## The places with a Here picture, by id: the star, the giants, the extras, the wormholes (a rocky world has its map).
static func pictured(sys: Dictionary) -> Array:
	var out := ["star"]
	for body in sys["planets"]:
		if giant(body):
			out.append(str(body["id"]))
	for body in sys.get("extras", []) + sys["wormholes"]:
		out.append(str(body["id"]))
	return out


## The prompt for a place's Here picture ("" while its words aren't written; a wormhole's from code's facts alone).
static func picture_prompt(sys: Dictionary, id: String) -> String:
	var star := "a %s sun" % STAR_COLOURS.get(str(sys["star"]["class"]), "yellow")
	if id.begins_with("w"):
		return PICTURE_FRAME % ["a wormhole near %s: a ring of blue-white light round a dark throat that bends the stars behind it" % star, "The light curls into the throat in a slow spiral."]
	var said := look(sys, id)
	if said == "":
		return ""
	var subject := ""
	if id == "star":
		subject = "%s, a huge sphere of glowing %s plasma, close, its churning surface filling most of the frame" % [star, STAR_COLOURS.get(str(sys["star"]["class"]), "yellow")]
		if not sys.get("companion", {}).is_empty():
			subject += ", a smaller %s sun nearby" % STAR_COLOURS.get(str(sys["companion"]["class"]), "red")
	else:
		var body := _body(sys, id)
		var sort := str(body.get("type", "planet"))
		subject = "%s %s" % ["an" if "aeiou".contains(sort[0]) else "a", sort]
		var colours: Array = sys.get("words", {}).get("bands:" + id, [])
		if colours.size() == 3:
			subject += " with bands of %s, %s and %s" % colours
		elif str(body.get("kind", "")) == "extra":
			subject += " in space near a planet"
	return PICTURE_FRAME % [subject, said]


## A planet or extra by id ({} if none).
static func _body(sys: Dictionary, id: String) -> Dictionary:
	for body in sys["planets"] + sys.get("extras", []):
		if str(body["id"]) == id:
			return body
	return {}


## A giant's three band colours, palest first ([] if not picked yet).
static func bands(sys: Dictionary, body: Dictionary) -> Array[Color]:
	var out: Array[Color] = []
	for name in sys.get("words", {}).get("bands:" + str(body["id"]), []):
		out.append(Color.html(str(BAND_COLOURS.get(str(name), "9a9a9a"))))
	return out


## What's been written so far, a line each, for the next layer.
static func _so_far(sys: Dictionary) -> Array:
	var out := []
	if look(sys, "star") != "":
		out.append("The star, %s: %s" % [sys["name"], look(sys, "star")])
	if look(sys, "sky") != "":
		out.append("The sky: %s" % look(sys, "sky"))
	for body in sys["planets"] + sys.get("extras", []):
		if look(sys, str(body["id"])) != "":
			out.append("%s (%s): %s" % [body["name"], body["type"], look(sys, str(body["id"]))])
	return out


static func _companion(sys: Dictionary) -> String:
	var companion: Dictionary = sys.get("companion", {})
	if companion.is_empty():
		return ""
	return " It has a close companion, a second, cooler sun: %s" % Galaxy.CLASS_NOTES.get(str(companion["class"]), "")


static func _sky(sys: Dictionary) -> Array:
	var stars := float(sys.get("sky", {}).get("stars", 0.6))
	var out := ["the stars %s" % ("thick across the sky" if stars > 0.7 else ("scattered evenly" if stars > 0.5 else "thin and far apart")),
		"the galaxy's band, a glowing strip with dark lanes of dust, across the sky"]
	if not sys.get("companion", {}).is_empty():
		out.append("the second sun, bright and close")
	if not sys.get("belt", {}).is_empty():
		out.append("an asteroid belt between the planets, a faint band of rocks")
	out.append("%d planets, seen as bright points" % sys["planets"].size())
	return out


static func _planet_line(body: Dictionary) -> String:
	var size := ""
	if float(body["radius"]) < 4.0:
		size = "small " if float(body["radius"]) < 1.8 else ("large " if float(body["radius"]) > 2.4 else "")
	var life: String = {"none": "no life", "simple": "simple life", "complex": "complex life"}.get(str(body.get("life", "none")), "no life")
	var called := "; a name of its own, beginning with '%s'" % body.get("sound", "") if bool(body.get("special", false)) else " (named %s)" % body["name"]
	return "- %s: a %s%s, %s%s" % [body["id"], size, body.get("type", "planet"), life, called]


## The part of the theme heard from arriving.
static func _heard(sys: Dictionary) -> String:
	for part in sys["trouble"]["parts"]:
		if str(part["at"]) == "":
			return str(part["part"])
	return "low"


## The extra a layer "extra:x1" is for.
static func _extra(sys: Dictionary, layer: String) -> Dictionary:
	var id := layer.trim_prefix("extra:")
	return sys["extras"].filter(func(e: Dictionary) -> bool: return str(e["id"]) == id)[0]


static func _extra_line(extra: Dictionary, sys: Dictionary) -> String:
	var near := Galaxy.place(sys, str(extra.get("near", "")))
	var what := str(extra.get("type", "station"))
	var article := "an" if "aeiou".contains(what[0]) else "a"
	if bool(sys.get("uncharted", false)):
		return "- %s: %s %s, near %s" % [extra["id"], article, what, near.get("name", "a planet")]
	return "- %s: %s %s, near %s; its name begins with '%s'" % [extra["id"], article, what, near.get("name", "a planet"), extra.get("sound", "")]


static func _object(title: String, properties: Dictionary) -> Dictionary:
	return {"title": title, "type": "object", "required": properties.keys(), "properties": properties}


## A list answer, one item per place, each by its id (code matches them back by id, never by order).
static func _list(title: String, key: String, bodies: Array) -> Dictionary:
	var ids := bodies.map(func(b: Dictionary) -> String: return str(b["id"]))
	var item := _object("", {"id": {"type": "string", "enum": ids}, "name": {"type": "string"}, "look": {"type": "string"}})
	item.erase("title")
	return _object(title, {key: {"type": "array", "items": item, "minItems": ids.size(), "maxItems": ids.size()}})


## Words from the model made safe to show: one line, trimmed, cut to the limit at a word.
static func clean(said: Variant, limit: int) -> String:
	return _clean(said, limit)


static func _clean(said: Variant, limit: int) -> String:
	var text := str(said).replace("\n", " ").strip_edges()
	if text.length() > limit:
		text = text.left(limit)
		var cut := text.rfind(" ")
		text = (text.left(cut) if cut > limit / 2.0 else text).strip_edges() + "…"
	return text
