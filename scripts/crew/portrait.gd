extends RefCounted
# gdlint: disable=max-line-length
## The crew's portraits (Russell, 26 Dec 2026): each head of department (crew.gd) has one, painted by the
## painter from their name, department and line and the captain's Crew line, as written
## (golden rule 4), in code's frame (ask), one painting at a time and one a person (rule 1). Kept on their card:
## "portrait" its file, "portrait_of" the words it was painted from, so a person typed over or asked again is
## due a new one (due). Painted in the yard's Crew step (crew_stage.gd), and in flight for a ship launched
## without (chatterer.gd); a plain stand-in is shown till it comes (face.gd: rule 2).

const Crew = preload("res://scripts/crew/crew.gd")

## A portrait's side in pixels (the painter's own size here: shown at 36 to 96), and its frame: code's words
## round the captain's and the storyteller's. One frame for all, so three portraits read as one crew. The
## ship's own description isn't in it (Russell, 26 Dec: "all the portraits have the ship behind them: just
## their plain portrait"): with it first the ship was in 12 portraits of 21, last in 6, and it was the only
## place the ship came from (llm-tuning.md, 26 Dec); nor is the ship named as a thing not to paint, since
## saying a thing isn't in the picture names it.
const SIDE := 384
const FRAME := "A head-and-shoulders portrait of one person, alone, facing the viewer: %s, the head of %s.%s A painted illustration in soft warm light on a plain dark background, nothing behind them: no text, no lettering, no frame.%s"


## What a person's portrait is painted from: their name, department and line. Changed, a new one's due.
static func words(card: Dictionary) -> String:
	var named := str(card.get("name", "")).strip_edges()
	return "%s|%s|%s" % [named if named != "" else Crew.plain_name(card), card.get("dept", ""), str(card.get("about", "")).strip_edges()]


## The painter's ask for a person's portrait (painter.gd's): code's frame round their name, department and line
## and the captain's Crew line, each as written (rule 4); kept whole, not cut out. Its seed
## is their own, so the same person is the same face.
static func ask(ship: Dictionary, card: Dictionary) -> Dictionary:
	var named := str(card.get("name", "")).strip_edges()
	var about := str(card.get("about", "")).strip_edges()
	if about != "" and not ".!?".contains(about.right(1)):
		about += "."
	var crew_line := Crew.line(ship)
	var said := FRAME % [named if named != "" and named != Crew.plain_name(card) else "someone", card.get("dept", "a department"),
		" " + about if about != "" else "", " The crew they belong to, in their captain's words: %s." % crew_line.trim_suffix(".") if crew_line != "" else ""]
	return {"prompt": said.strip_edges(), "seed": absi(hash(str(ship.get("name", "")) + words(card))) % 1000000 + 1, "reference": "",
		"width": SIDE, "height": SIDE, "cut": false}


## The file a person's portrait is painted to, in whichever folder: one a person, painted over by a newer one.
static func file(card: Dictionary) -> String:
	return "portrait_%s.png" % card.get("id", "c")


## A person's portrait, if there's one to show ("" none: the plain stand-in).
static func path(card: Dictionary) -> String:
	var at := str(card.get("portrait", ""))
	return at if at != "" and FileAccess.file_exists(at) else ""


## Whether a person's portrait is still to paint: none, or painted from other words than theirs now; and not
## already tried ASKS times for these words (rule 1: never painted for ever).
static func due(card: Dictionary) -> bool:
	if int(card.get("portrait_asks", 0)) >= Crew.ASKS:
		return false
	return path(card) == "" or str(card.get("portrait_of", "")) != words(card)


## The first of a crew still due a portrait (-1 none).
static func next(crew: Array) -> int:
	for i in crew.size():
		if due(crew[i]):
			return i
	return -1


## A portrait painted for a person from these words (portrait_words, as they were when it was asked for).
static func kept(card: Dictionary, at: String, of: String) -> void:
	card["portrait"] = at
	card["portrait_of"] = of
	card.erase("portrait_asks")


## A portrait that couldn't be painted, counted.
static func missed(card: Dictionary) -> void:
	card["portrait_asks"] = int(card.get("portrait_asks", 0)) + 1


## A person as they go with a ship: a portrait painted from other words than theirs now left behind (a new
## one's painted in flight), and the count of tries with it.
static func settled(card: Dictionary) -> Dictionary:
	var going: Dictionary = card.duplicate()
	if path(going) == "" or str(going.get("portrait_of", "")) != words(going):
		going.erase("portrait")
		going.erase("portrait_of")
	going.erase("portrait_asks")
	return going


## The letter on a person's stand-in: their name's first, their department's when they're known only by it.
static func initial(card: Dictionary) -> String:
	var named := str(card.get("name", "")).strip_edges()
	if named == "" or named == Crew.plain_name(card):
		named = str(card.get("dept", "")).trim_prefix("the ")
	return named.left(1).to_upper()
