extends RefCounted
## How the fake makers take their time (fake_words.gd, fake_painter.gd, fake_shaper.gd): a model's
## load onto the card when it isn't there, then the making, each as long as a real model takes, so
## waiting can be felt and tested before any real model. Times from the jump timing (llm-tuning.md);
## tests set scale to 0 (one frame each).

## Seconds, measured by the jump timing (24 Dec 2026, llm-tuning.md, an RTX 3080 Ti, 12 GB): each model's
## making once loaded, and its load onto the card.
const TIMES := {
	"words": 3.0,  # one answer on qwen3.5:9b (22 s for a system's five layers and its picture prompts)
	"painter": 1.3,  # one picture on FLUX.2 Klein, loaded
	"rough": 1.0,  # a rough shape on TripoSR (0.7 to 2.0 s)
	"whole": 30.0,  # a whole model on TRELLIS.2: 45 s with its load, from cold; the split 30 + 15 is a guess
	"load_words": 16.0,  # the 9B onto the card (12 to 20 s)
	"load_painter": 21.0,  # Klein (15 to 27 s)
	"load_rough": 30.0,  # TripoSR (21 to 42 s)
	"load_whole": 15.0,  # TRELLIS.2 (its load not timed alone)
	"music": 16.0,  # a theme's three parts on ACE-Step's base model (4.6 to 6.3 s a part, 25 Dec 2026)
	"load_music": 5.0,  # ACE-Step's base model, once the disk has it (53 s the very first time)
}

## Every fake's times multiplied by this: 0 in tests (a frame each), 1 in the game.
static var scale := 1.0
## Seconds for a step, in place of its time and the scale (tests: a slow whole model with the rest at once).
static var overrides := {}


## How long a step of TIMES takes now.
static func seconds(step: String) -> float:
	return float(overrides[step]) if overrides.has(step) else float(TIMES[step]) * scale


## Waits for a step of TIMES (at least a frame). False if stopped meanwhile: stopped() is true.
static func pause(node: Node, step: String, stopped: Callable) -> bool:
	var until := Time.get_ticks_msec() + int(seconds(step) * 1000.0)
	if not node.is_inside_tree():
		return false
	await node.get_tree().process_frame
	while is_instance_valid(node) and node.is_inside_tree() and Time.get_ticks_msec() < until and not stopped.call():
		await node.get_tree().process_frame
	return is_instance_valid(node) and node.is_inside_tree() and not stopped.call()  # (its maker gone meanwhile, a test's: stopped)
