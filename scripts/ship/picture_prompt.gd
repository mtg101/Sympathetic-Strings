extends RefCounted
# gdlint: disable=max-line-length
## What the painter is asked for in the yard (concept: "The yard", pictures): the player's own words,
## exactly as written (golden rule 4), in a frame code writes: the whole ship hovering in mid-air on
## its own, seen from its front three-quarters at eye level, on a plain black background (WAISAD's
## lessons: asked from a little above, shapes came out tipped). "Hovering in mid-air" keeps a ship
## described like a boat off the water; words about space or the future made Klein add a stock
## starship beside odd shapes (llm-tuning.md, the frame's two rounds, 24 Dec). Black, as the picture's
## cut out in the painter's own job (BiRefNet) and shown on the yard's backdrop: on black Klein drew no
## shadow (on dark grey it drew one under every ship), no bright colour bleeds onto the ship, it's what
## TRELLIS.2 crops onto anyway, and it cut cleanly even round the black Hive (llm-tuning.md, 24 Dec).
## So there's no question for the words model: the 9B's pick of a bright colour that's nowhere on the
## ship went with the bright backgrounds.

## The picture's background, always.
const BACKGROUND := "plain black"
const FRAME := "A spaceship hovering in mid-air, the whole of it on its own with nothing cut off, seen from its front three-quarters at eye level, in soft even light, on a flat %s background: no shadow, no text, no stars. %s"


## The painter's prompt: code's frame round the player's words, as written.
static func prompt(description: String, looks: String) -> String:
	var words := description.strip_edges()
	if words != "" and not ".!?".contains(words.right(1)):
		words += "."  # (so the looks that follow read as their own sentence; the words themselves untouched)
	var said := FRAME % [BACKGROUND, words]
	if looks.strip_edges() != "":
		said += " It looks like this: %s." % looks.strip_edges().trim_suffix(".")
	return said
