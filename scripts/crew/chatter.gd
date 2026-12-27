extends RefCounted
# gdlint: disable=max-line-length
## The ship's channel (concept: "The ship's channel"; Russell, 25 Dec 2026): the ship's AI and its crew talking, in
## bursts of a few short messages, like a crew's chat. Code decides everything but the words (golden rule 3): who
## speaks and in what order (its dice, the ship's AI the likeliest), what about (a fact of what's just happened,
## code's own sentence; or an everyday topic rolled from code's list), and how many messages. The words model
## writes each message, told the ship's sheet, the crew, the last few messages and that fact or topic, and only
## that. Budgets (rule 1): SYSTEM_BURSTS a system, MESSAGES a burst at most, each message cut to LIMIT, KEPT in
## the save: only what the window can show and the next ask needs, nothing line by line past that (Russell, 25
## Dec 2026). What's remembered is the channel's own last messages (RECALLED of them go in each ask): one shared
## memory, all code's.

const SeededRng = preload("res://scripts/util/seeded_rng.gd")
const Crew = preload("res://scripts/crew/crew.gd")

const SYSTEM_BURSTS := 12
const MESSAGES := [3, 5]  # a burst's fewest and most
const ALONE := [1, 2]  # with nobody aboard: the ship, to its captain
const LIMIT := 160
const KEPT := 12
const RECALLED := 8
## How much likelier the ship's AI is to speak than any one of the crew.
const SHIP_WEIGHT := 3
const TOPICS := ["what's for dinner", "whose turn it is to clean the galley", "a letter from home", "a noise in the vents nobody can find", "the coffee",
	"a debt from last night's card game", "what they'll do when they get home", "a strange dream someone had", "the laundry", "a song stuck in someone's head",
	"the last port they were in", "a plant someone's growing in a mug", "who snores", "a book being passed round", "a birthday coming up", "the weather back home"]
const SYSTEM := "You write the chat channel of a spaceship's crew, for a space game: short messages, the way a small crew who know each other well type to each other. The ship's AI is on the channel too, one of the voices aboard: it speaks to the captain and the crew in its own personality, and never describes the scene. Each message is one or two short sentences, at most 25 words, in that speaker's own manner. They chat; they don't narrate or explain. Never contradict the facts you're given, and never invent an event, a danger or a discovery. They call the player \"captain\", never \"he\" or \"she\". No emoji, no hashtags, no stage directions, no name at the start of a message."


## Who speaks in a burst, in order: ids (Crew.SHIP or a crew member's), the ship's AI the likeliest, nobody
## twice running. With nobody aboard, the ship alone.
static func speakers(game: Dictionary, rng: RandomNumberGenerator) -> Array:
	var crew: Array = game.get("ship", {}).get("crew", [])
	if crew.is_empty():
		var alone := []
		alone.resize(rng.randi_range(ALONE[0], ALONE[1]))
		alone.fill(Crew.SHIP)
		return alone
	var hat := []
	for i in SHIP_WEIGHT:
		hat.append(Crew.SHIP)
	for each: Dictionary in crew:
		hat.append(str(each["id"]))
	var order := []
	for i in rng.randi_range(MESSAGES[0], MESSAGES[1]):
		var who := str(hat[rng.randi_range(0, hat.size() - 1)])
		while not order.is_empty() and who == str(order[-1]):
			who = str(hat[rng.randi_range(0, hat.size() - 1)])
		order.append(who)
	return order


## An everyday topic, by the dice.
static func topic(rng: RandomNumberGenerator) -> String:
	return str(TOPICS[rng.randi_range(0, TOPICS.size() - 1)])


## The dice for the journey's next burst (each its own roll).
static func dice(game: Dictionary) -> RandomNumberGenerator:
	game["chatter_rolls"] = int(game.get("chatter_rolls", 0)) + 1
	return SeededRng.make(int(game.get("galaxy", {}).get("seed", 0)), "chatter:%d" % int(game["chatter_rolls"]))


## The question for the words model: these speakers' messages, in order, about a fact of what's just happened
## (happened), or with none the everyday topic. {messages, schema}
static func question(game: Dictionary, order: Array, happened: String, about: String) -> Dictionary:
	var ship: Dictionary = game.get("ship", {})
	var ship_name := Crew.called(game, Crew.SHIP)
	var manner := str(ship.get("sheet", {}).get("personality", "")).strip_edges()
	var lines := ["The ship: %s. %s" % [ship_name, str(ship.get("description", "")).strip_edges()]]
	lines.append("On the channel:\n- %s, the ship's AI. Its personality: %s" % [ship_name, manner if manner != "" else "plainly"])
	for each: Dictionary in ship.get("crew", []):
		lines[-1] += "\n- %s, head of %s: %s; goes on about %s.%s" % [each["name"], each["dept"], each["manner"], each["thing"],
			" " + str(each["about"]) if str(each.get("about", "")) != "" else ""]
	var before: Array = game.get("channel", []).slice(-RECALLED)
	if not before.is_empty():
		lines.append("The last messages:\n%s" % "\n".join(before.map(func(m: Dictionary) -> String: return "- from %s: \"%s\"" % [Crew.called(game, str(m["who"])), m["says"]])))
	if happened != "":
		lines.append("What has just happened (a fact; talk about this, each in their own way): %s" % happened)
	else:
		lines.append("Nothing is happening just now. They're talking about: %s. Don't mention where the ship is or anything outside it." % about)
	var rows := []
	for i in order.size():
		rows.append("%d. %s" % [i + 1, Crew.called(game, str(order[i]))])
	lines.append("Write these %d messages, in this order, each from the one named:\n%s\nFor each: \"from\", who it's from, and \"says\", only the words they type (their name isn't part of it)." % [order.size(), "\n".join(rows)])
	var names := []
	for who: String in order:
		if not Crew.called(game, who) in names:
			names.append(Crew.called(game, who))
	var one := {"type": "object", "required": ["from", "says"], "properties": {"from": {"type": "string", "enum": names}, "says": {"type": "string"}}}
	var schema := {"title": "chatter", "type": "object", "required": ["messages"],
		"properties": {"messages": {"type": "array", "minItems": order.size(), "maxItems": order.size(), "items": one}}}
	return {"messages": [{"role": "system", "content": SYSTEM}, {"role": "user", "content": "\n\n".join(lines)}], "schema": schema}


## An answer read as a burst: a message for each speaker, in code's order (who it says each is from is the
## words model's own bookkeeping, not read), each cut to LIMIT ([{who, says}]); [] unless there's one for
## every speaker.
static func burst(order: Array, answer: Variant) -> Array:
	var given: Variant = (answer as Dictionary).get("messages", []) if answer is Dictionary else []
	if not (given is Array) or (given as Array).size() < order.size():
		return []
	var messages := []
	for i in order.size():
		var says := str(given[i].get("says", "")).strip_edges().left(LIMIT) if given[i] is Dictionary else ""
		if says == "":
			return []
		messages.append({"who": str(order[i]), "says": says})
	return messages


## A message kept in the journey's channel, the oldest dropped past KEPT.
static func keep(game: Dictionary, message: Dictionary) -> void:
	var channel: Array = game.get("channel", [])
	channel.append(message)
	while channel.size() > KEPT:
		channel.pop_front()
	game["channel"] = channel


## Whether a system may still have a burst shown in it.
static func room(sys: Dictionary) -> bool:
	return int(sys.get("chatter", 0)) < SYSTEM_BURSTS
