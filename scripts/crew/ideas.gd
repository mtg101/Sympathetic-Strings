extends RefCounted
# gdlint: disable=max-line-length
## The crew's help with a trouble (plan: "The crew help with a system's trouble"; Russell, 25 Dec 2026): at a
## place the trouble's sent the ship to, each head of department aboard offers one idea of their own, and one of
## them says a word on a try of the captain's own. Code owns everything but the words (golden rule 3): who
## offers (every head aboard, one idea each), the approach each idea takes (its dice, from APPROACHES, no two
## alike at a place), who speaks about a try (its dice), and that an idea taken is a try like any other: judged,
## rolled and kept by the same code, no better odds for being theirs. The words model words the ideas, from the
## ship as written (rule 4), the place, what's been tried, each person's card and that approach; and the word,
## from what was tried and how code had it go. Budgets (rule 1): one idea a head a place (COUNT at most), asked
## for all together, ASKS times at most; one word a try of the captain's own. The screen never waits for either
## (rule 2: situation_panel.gd). Kept with the place: part["ideas"] ([{who, idea, taken}]), part["ideas_asks"];
## a try made on an idea carries whose it was ("by", "by_name"), a try with a word carries it ("word": {who, says}).
## With no words model there are no ideas and no word.

const SeededRng = preload("res://scripts/util/seeded_rng.gd")
const Crew = preload("res://scripts/crew/crew.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const Situation = preload("res://scripts/galaxy/situation.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")

## How often a place's ideas are asked for before it has none.
const ASKS := 2
## What an idea's cut to, and the shorter length the words model's asked for (live, 26 Dec: 3 of 18 ran past 130 and were cut mid-sentence).
const IDEA_LIMIT := 170
const ASKED_LIMIT := 130
const WORD_LIMIT := 160
## The approach an idea takes: code's dice give each head a different one, so three ideas don't read alike.
const APPROACHES := ["careful and slow", "bold, all at once", "kind", "sly", "by the book", "something nobody else would think of", "the cheapest way",
	"making friends with it", "loud", "patient: waiting for the right moment", "taking it apart to see how it works", "asking it nicely"]
const IDEAS := "You word the ideas a spaceship's heads of department offer their captain, in a space game, for dealing with what's wrong at the place the ship is at. Each offers one idea: one thing the ship or its crew could do here, now, said to the captain in that person's own manner, in one sentence of at most 18 words. Each idea starts from that person's own department's work and takes the approach given for it. The captain's words about their ship are always true: an idea may use what the ship is and has, and never gives it anything it hasn't. The ideas are plainly different from each other and from anything already tried here. An idea never says whether it will work, and never mentions dice or odds. No name at the start."
const WORD := "You write one line a spaceship's head of department says to their captain, in a space game, about what the captain has just tried at the place the ship is at, and how it went. One sentence, at most 20 words, in that person's own manner, seen from their own department. Never contradict what happened, and never invent an event, a danger or a discovery. They don't say what to try next, and never mention dice or odds. They call the player \"captain\", never \"he\" or \"she\". No name at the start."
const WENT := {"works": "it helped", "works at a cost": "it helped, at a cost to the ship", "goes wrong": "it went wrong"}


## Whether a place's ideas are still to ask for: it holds a lost part whose trouble's been written, there are
## crew aboard, it has no ideas yet and hasn't been asked ASKS times.
static func wanted(ship: Dictionary, sys: Dictionary, place_id: String) -> bool:
	var part := Trouble.part_at(sys, place_id)
	if str(part.get("state", "")) != "lost" or part.has("ideas") or int(part.get("ideas_asks", 0)) >= ASKS:
		return false
	return not (ship.get("crew", []) as Array).is_empty() and SystemWords.look(sys, "wrong:" + place_id) != ""


## The approach each of n ideas at a place takes, by the place's own dice: no two alike.
static func approaches(galaxy_seed: int, sys: Dictionary, part: Dictionary, n: int) -> Array:
	var rng := SeededRng.make(galaxy_seed, "system:%d/trouble/%s/ideas" % [int(sys.get("index", 0)), part.get("part", "")])
	var hat := APPROACHES.duplicate()
	var out := []
	for i in mini(n, hat.size()):
		out.append(hat.pop_at(rng.randi_range(0, hat.size() - 1)))
	return out


## One of the crew as the words model's told them: their name, department, manner, thing and line.
static func person(card: Dictionary) -> String:
	var about := str(card.get("about", "")).strip_edges()
	return "%s, head of %s: %s; goes on about %s.%s" % [card.get("name", Crew.plain_name(card)), card.get("dept", "a department"),
		card.get("manner", "plain"), card.get("thing", "nothing much"), " " + about if about != "" else ""]


## The question for the words model: one idea from each head aboard for the trouble at a place.
## {messages, schema, crew: their ids in the order asked}
static func question(ship: Dictionary, sys: Dictionary, place_id: String, galaxy_seed: int) -> Dictionary:
	var part := Trouble.part_at(sys, place_id)
	var crew: Array = (ship.get("crew", []) as Array).slice(0, Crew.COUNT)
	var takes := approaches(galaxy_seed, sys, part, crew.size())
	var before := Situation.tried(part)
	var rows := []
	var names := []
	for i in crew.size():
		rows.append("%d. %s Their idea's approach: %s." % [i + 1, person(crew[i]), takes[i]])
		names.append(str(crew[i]["name"]))
	var lines := [Situation.ship_words(ship), Situation.scene(sys, place_id), "Already tried here:\n" + before if before != "" else "Nothing tried here yet."]
	lines.append("The heads of department, and the approach each one's idea takes:\n%s" % "\n".join(rows))
	lines.append("Give each one's idea, in that order: \"from\", who it's from, and \"idea\", only the words they say to the captain (at most %d letters)." % ASKED_LIMIT)
	var one := {"type": "object", "required": ["from", "idea"], "properties": {"from": {"type": "string", "enum": names}, "idea": {"type": "string"}}}
	var schema := {"title": "crew ideas", "type": "object", "required": ["ideas"],
		"properties": {"ideas": {"type": "array", "minItems": crew.size(), "maxItems": crew.size(), "items": one}}}
	return {"messages": [{"role": "system", "content": IDEAS}, {"role": "user", "content": "\n\n".join(lines)}], "schema": schema,
		"crew": crew.map(func(c: Dictionary) -> String: return str(c["id"]))}


## An answer read as ideas, in code's order ([{who, idea, taken}]): one a head, each cut to IDEA_LIMIT, an empty
## one or one said twice left out. [] if it's no use.
static func read(ids: Array, answer: Variant) -> Array:
	var given: Variant = (answer as Dictionary).get("ideas", []) if answer is Dictionary else []
	if not (given is Array):
		return []
	var ideas := []
	var said := {}
	for i in mini(ids.size(), (given as Array).size()):
		var idea := SystemWords.clean(given[i].get("idea", "") if given[i] is Dictionary else "", IDEA_LIMIT)
		if idea == "" or said.has(idea.to_lower()):
			continue
		said[idea.to_lower()] = true
		ideas.append({"who": str(ids[i]), "idea": idea, "taken": false})
	return ideas


## An ask for a place's ideas answered (reply as Game.makers.ask gives it), counted unless it was only stopped or
## refused for the queue; its ideas kept if it gave any. Whether it did.
static func apply(part: Dictionary, ids: Array, reply: Dictionary, stopped: bool) -> bool:
	if not stopped:
		part["ideas_asks"] = int(part.get("ideas_asks", 0)) + 1
	var ideas := read(ids, reply.get("data", null)) if reply.get("ok", false) else []
	if ideas.is_empty():
		return false
	part["ideas"] = ideas
	return true


## The ideas at a place not yet taken, while its part's still lost.
static func open(part: Dictionary) -> Array:
	if str(part.get("state", "")) != "lost":
		return []
	return (part.get("ideas", []) as Array).filter(func(each: Dictionary) -> bool: return not bool(each.get("taken", false)))


## Whoever's idea is taken: theirs is marked, and comes back ("" if they've none open here).
static func take(part: Dictionary, who: String) -> String:
	for each: Dictionary in open(part):
		if str(each["who"]) == who:
			each["taken"] = true
			return str(each["idea"])
	return ""


## Who says a word on the latest try at a place, by its own dice ({} with nobody aboard).
static func speaker(galaxy_seed: int, sys: Dictionary, part: Dictionary, crew: Array) -> Dictionary:
	if crew.is_empty():
		return {}
	var rng := SeededRng.make(galaxy_seed, "system:%d/trouble/%s/word %d" % [int(sys.get("index", 0)), part.get("part", ""), (part.get("tries", []) as Array).size()])
	return crew[rng.randi_range(0, crew.size() - 1)]


## The question for the words model: this person's word on a try of the captain's (t, as kept) and how it went.
static func word_question(ship: Dictionary, sys: Dictionary, place_id: String, card: Dictionary, t: Dictionary) -> Dictionary:
	var went := str(WENT.get(str(t.get("outcome", "")), "it went wrong"))
	var paid: Dictionary = t.get("cost", {})
	if not paid.is_empty():
		went += " (%s, %s)" % [paid.get("what", "a jolt"), paid.get("lasts", "for now")]
	var state := str(Trouble.part_at(sys, place_id).get("state", "lost"))
	went += {"back": ". This place is now put right, and its part of the music is back.", "sour": ". This place's part of the music is back, but sour and out of tune.",
		"lost": ". This place isn't put right yet."}.get(state, ".")
	var lines := [Situation.ship_words(ship), Situation.scene(sys, place_id), "Who speaks: %s" % person(card)]
	lines.append("The captain tried: \"%s\"\nHow it went: %s\nAs it was told: %s" % [t.get("attempt", ""), went, t.get("told", "")])
	lines.append("Give \"says\": only the words %s says to the captain about it." % card.get("name", "they"))
	var schema := {"title": "crew word", "type": "object", "required": ["says"], "properties": {"says": {"type": "string"}}}
	return {"messages": [{"role": "system", "content": WORD}, {"role": "user", "content": "\n\n".join(lines)}], "schema": schema}


## The word read, safe to show ("" none).
static func word_of(answer: Variant) -> String:
	return SystemWords.clean(answer.get("says", "") if answer is Dictionary else "", WORD_LIMIT)
