extends RefCounted
# gdlint: disable=max-line-length
## Dealing with a system's trouble at one of its places (concept: "Situations"): the player types what they
## try; the words model judges how well it fits (good, fair, poor), and only that; code rolls the outcome by
## that judgement and, if it costs, what the cost hits and how long (trouble.gd, golden rule 3); the words model
## tells what happened, held to code's roll and cost. The player's words about their ship are given whole and
## are always true (rule 4). Fixed from the try-out's faults (llm-tuning.md, 24 Dec 2026): the judge is shown
## what each mark means and told a repeat is poor; the teller is given the cost, never asked to invent one, and
## never handed the bookkeeping's words (dice, steps). A place takes a few tries that help before it's put right
## (Trouble.STEPS): till the last, the teller's told it eases but isn't put right yet.

const Trouble = preload("res://scripts/galaxy/trouble.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")

const SAID_LIMIT := 700
## The longest try the box takes (what the AI is fed stays bounded: rule 1).
const TRY_LIMIT := 240

const JUDGE := "You judge one idea in a space game. Judge only how well it fits: the captain's ship (their own words, always true), what's here, and what's been tried. You never decide whether it works: dice do that.\n\n- good: it uses the ship's own nature or something particular to this place cleverly (a ship of singing pipes sings to a creature that hears music).\n- fair: a sensible try that would suit any ship (scan it, call out to it, go closer carefully).\n- poor: it ignores the ship and the place, can't work here, or repeats something already tried here.\n\nMost ideas are fair. Answer \"fit\" (good, fair or poor) and \"why\" in one short sentence."
const TELL := "You tell a space game's story, in two to four sentences, speaking to the captain as \"you\". Tell exactly the outcome you're given, neither softer nor harsher; never mention dice, steps, rolls or odds; don't repeat the captain's words back. The captain's words about their ship are always true: never take away anything the ship is or has. A cost is exactly the one given, lasting only as long as given: nothing permanent beyond it."
## What the teller's told for a try that helps but doesn't yet put the place right.
const HELPS := {
	"works": "It helps: what's wrong here eases, clearly, but it is NOT put right yet and the lost part of the music is NOT back yet (a faint hint of it at most). Leave something plainly still to do, and don't say what.",
	"works at a cost": "It helps: what's wrong here eases, clearly, but it is NOT put right yet and the lost part of the music is NOT back yet (a faint hint of it at most); and it costs the ship: %s, %s. Leave something plainly still to do, and don't say what.",
}
## How near a place is to put right, by how many helping tries it still needs (words for the teller, never numbers).
const NEAR := {1: "it's nearly put right; one more good push would do it.", 2: "it's partly eased, with a fair way still to go.", 3: "nearly all of it is still wrong."}
const OUTCOMES := {
	"works": "It works: what's wrong here is put right, and the lost part of the music comes back, heard again through the hull.",
	"works at a cost": "It works, and the lost part of the music comes back, heard again through the hull, but it costs the ship: %s, %s.",
	"goes wrong": "It doesn't work: what's wrong here stays wrong, and it costs the ship: %s, %s.",
	"sour": "It isn't enough: what's wrong here is never truly put right, but the lost part of the music comes back anyway, sour and out of tune, marked by how badly it went; and it costs the ship: %s, %s.",
}


## The player's ship as the model reads it: its name and their own words, then what it has (strengths).
static func ship_words(ship: Dictionary) -> String:
	var called := str(ship.get("name", "")).strip_edges()
	var lines := ["The ship: %s. %s" % [called if called != "" else "unnamed", str(ship.get("description", "")).strip_edges()]]
	for each in strengths(ship):
		lines.append("%s: %s." % each)
	return " ".join(lines)


## What the ship has that a try can use, as [kind, words] pairs: its keynote, any earlier features, and each
## resonance it carries, each with its cost. Shown to the captain on the situation panel, and told to the model.
static func strengths(ship: Dictionary) -> Array:
	var out := []
	var key := ShipSheet.keynote(ship)
	if not key.is_empty():
		out.append(["Keynote", ShipSheet.double_edged(str(key["what"]), str(key.get("cost", "")))])
	for feature in ShipSheet.earlier_features(ship):
		out.append(["Also", ShipSheet.double_edged(str(feature.get("feature", "")), str(feature.get("drawback", "")))])
	for r in ShipSheet.resonances(ship):
		out.append(["Resonance", ShipSheet.double_edged(str(r.get("what", "")), str(r.get("cost", "")))])
	return out


## What's here at a place, for both questions: the system's trouble, the place and what's wrong there.
static func scene(sys: Dictionary, place_id: String) -> String:
	var p := Galaxy.place(sys, place_id)
	var lines := ["The system, %s: %s" % [sys["name"], SystemWords.look(sys, "trouble")]]
	lines.append("Here, at %s: %s %s" % [p.get("name", place_id), SystemWords.look(sys, place_id), SystemWords.look(sys, "wrong:" + place_id)])
	if SystemWords.look(sys, "goal:" + place_id) != "":
		lines.append("The captain's goal here: %s" % SystemWords.look(sys, "goal:" + place_id))
	return "\n".join(lines)


## What's been tried at this place already, a line each ("" none).
static func tried(part: Dictionary) -> String:
	return "\n".join(part.get("tries", []).map(func(t: Dictionary) -> String: return "- Tried: \"%s\" (it %s). %s" % [t["attempt"], "didn't work" if t["outcome"] == "goes wrong" else "helped", t["told"]]))


## The judge's question for a try: {messages, schema}.
static func judge(ship: Dictionary, sys: Dictionary, place_id: String, attempt: String) -> Dictionary:
	var part := Trouble.part_at(sys, place_id)
	var before := tried(part)
	var user := "%s\n\n%s\n\n%s\n\nThe captain tries: \"%s\"" % [ship_words(ship), scene(sys, place_id), "Already tried here:\n" + before if before != "" else "Nothing tried here yet.", attempt]
	var schema := {"title": "situation judge", "type": "object", "required": ["fit", "why"], "properties": {"fit": {"type": "string", "enum": ["good", "fair", "poor"]}, "why": {"type": "string"}}}
	return {"messages": [{"role": "system", "content": JUDGE}, {"role": "user", "content": user}], "schema": schema}


## The teller's question for a try, told code's outcome ("works", "works at a cost", "goes wrong", "sour") and cost.
## judged: [fit, why] from the judge, so the telling can say what the ship's own nature did for it. left: how many
## more tries that help it still needs after this one (said in words, never as a number).
static func tell(ship: Dictionary, sys: Dictionary, place_id: String, attempt: String, outcome: String, paid: Dictionary, put_right := true,
		judged := [], left := 0) -> Dictionary:
	var part := Trouble.part_at(sys, place_id)
	var before := tried(part)
	var happens := said_plainly(outcome, {}, put_right, false)
	if outcome != "works":
		happens = happens % [paid.get("what", "a jolt"), paid.get("lasts", "for now")]
	if judged.size() == 2 and str(judged[1]) != "":
		happens += "\nHow well the idea suited the ship and this place: %s (%s). If it used something of the ship's own, say what that did, well or badly." % [judged[0], judged[1]]
	if not put_right and outcome != "sour":
		happens += "\nStill to do here: %s End with one short sentence that turns back to it: what of the goal is still undone, as the ship would put it to its captain, never telling them what to try." % NEAR[clampi(left, 1, NEAR.size())]
	var user := "%s\n\n%s\n\n%s\n\nThe captain tries: \"%s\"\nWhat happens: %s" % [ship_words(ship), scene(sys, place_id), "Before:\n" + before if before != "" else "", attempt, happens]
	var schema := {"title": "situation tell", "type": "object", "required": ["telling"], "properties": {"telling": {"type": "string"}}}
	return {"messages": [{"role": "system", "content": TELL}, {"role": "user", "content": user}], "schema": schema}


## What happens, in code's plain words: for the teller (filled false: the cost's places left as %s) or, filled, to
## show if the teller gives nothing.
static func said_plainly(outcome: String, paid: Dictionary, put_right: bool, filled := true) -> String:
	var plain := str(OUTCOMES[outcome] if put_right or not HELPS.has(outcome) else HELPS[outcome])
	return plain % [paid.get("what", "a jolt"), paid.get("lasts", "for now")] if filled and plain.contains("%s") else plain


## The judge's answer read: its fit (fair if it gave none code knows) and why.
static func fit_of(answer: Variant) -> Array:
	var fit := str(answer.get("fit", "")) if answer is Dictionary else ""
	return [fit if Trouble.ODDS.has(fit) else "fair", SystemWords.clean(answer.get("why", "") if answer is Dictionary else "", 200)]


## The teller's answer read, safe to show ("" if none).
static func telling_of(answer: Variant) -> String:
	return SystemWords.clean(answer.get("telling", "") if answer is Dictionary else "", SAID_LIMIT)
