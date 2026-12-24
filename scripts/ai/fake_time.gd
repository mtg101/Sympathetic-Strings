extends RefCounted
## How the fake makers take their time (fake_words.gd, fake_painter.gd, fake_shaper.gd): a model's
## load onto the card when it isn't there, then the making, each as long as a real model takes, so
## waiting can be felt and tested before any real model. Times are guesses until the jump timing
## measures them (plan.md); tests set scale to 0 (one frame each).

## Seconds, from WAISAD's timings on a 12 GB card (concept: "Hiding the work"): put the jump timing's
## measured numbers here when they come.
const GUESSED := {
	"words": 3.0,  # reading the player's words into numbers, on qwen3.5:9b
	"painter": 5.0,  # one picture on FLUX.2 Klein
	"rough": 6.0,  # a rough shape on TripoSR
	"whole": 70.0,  # a whole model on TRELLIS.2 (40 to 100 s)
	"load": 25.0,  # a model onto the card (20 to 30 s in WAISAD)
}

## Every fake's times multiplied by this: 0 in tests (a frame each), 1 in the game.
static var scale := 1.0


## Waits seconds (scaled; at least a frame). False if stopped meanwhile: stopped() is true.
static func pause(node: Node, seconds: float, stopped: Callable) -> bool:
	var until := Time.get_ticks_msec() + int(seconds * scale * 1000.0)
	await node.get_tree().process_frame
	while Time.get_ticks_msec() < until and not stopped.call():
		await node.get_tree().process_frame
	return not stopped.call()
