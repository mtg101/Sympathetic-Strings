extends RefCounted
# gdlint: disable=max-line-length
## What the painter is asked for in the yard (concept: "The yard", pictures): the player's own words,
## exactly as written (golden rule 4), in a frame code writes: the whole ship hovering in mid-air on
## its own, seen from its front three-quarters at eye level, on a flat background of one bright colour
## (WAISAD's lessons: asked from a little above, shapes came out tipped; one plain colour cuts out
## cleanly). "Hovering in mid-air" keeps a ship described like a boat off the water; words about space
## or the future made Klein add a stock starship beside odd shapes (llm-tuning.md, the frame's two
## rounds, 24 Dec). The words model's one small question is which background colour, from code's
## list, is nowhere on the ship, so the shaper can cut it out (rule 3: the list is code's; the model
## only picks).

## The question's title (makers.gd and the fake's answers know it by this).
const TITLE := "picture background"
## The bright colours a picture's background can be: code's list.
const BACKGROUNDS := ["bright green", "bright blue", "magenta", "bright yellow", "orange", "cyan"]
## When the question can't be answered: the picture's still painted (rule 2).
const DEFAULT_BACKGROUND := "bright green"
const SYSTEM_PROMPT := ("A player has described their spaceship. It will be painted on a flat background of one bright colour, which is then cut away, "
	+ "so the background must be a colour that's nowhere on the ship, not even in its lights or glow. Pick that colour from the list.")


## The question for the words model: which background colour is nowhere on this ship.
static func question(description: String, looks: String) -> Array:
	var said := "The player's own words: %s" % description.strip_edges()
	if looks.strip_edges() != "":
		said += "\nWhat it looks like: %s" % looks.strip_edges()
	return [{"role": "system", "content": SYSTEM_PROMPT}, {"role": "user", "content": said}]


## The reply's shape: one colour from the list.
static func schema() -> Dictionary:
	return {"title": TITLE, "type": "object", "required": ["background"], "properties": {"background": {"type": "string", "enum": BACKGROUNDS}}}


## The background from a reply's data: one from the list, else the default.
static func background_from(data: Variant) -> String:
	var said := str(data.get("background", "")) if data is Dictionary else ""
	return said if BACKGROUNDS.has(said) else DEFAULT_BACKGROUND


## The painter's prompt: code's frame round the player's words, as written.
static func prompt(description: String, looks: String, background: String) -> String:
	var words := description.strip_edges()
	if words != "" and not ".!?".contains(words.right(1)):
		words += "."  # (so the looks that follow read as their own sentence; the words themselves untouched)
	var said := "A spaceship hovering in mid-air, the whole of it on its own with nothing cut off, seen from its front three-quarters at eye level, in soft even light, on a flat %s background: no shadow, no text, no stars. %s" % [background, words]
	if looks.strip_edges() != "":
		said += " It looks like this: %s." % looks.strip_edges().trim_suffix(".")
	return said
