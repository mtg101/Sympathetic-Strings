extends Node
## What every painter offers: one picture from words, written to a PNG file. FakePainter draws a
## placeholder in code; the real one (FLUX.2 Klein through ComfyUI) comes in after the jump timing.
## Asked through Makers (makers.gd), one picture at a time.
##
##   var made := await painter.paint({"prompt": "...", "seed": 3}, "user://yard/picture_1.png")
##   # {ok, path, error, ms}

const STOPPED := "stopped"


func stop() -> void:
	pass


## Lets the card go, for another model (Makers calls it when the card changes hands).
func unload() -> void:
	pass


## What this maker is loading or starting right now, for the loading badge ("" nothing).
func loading() -> String:
	return ""


func describe() -> String:
	return "none"


## ask: {"prompt": words, "seed": int, "reference": a PNG to start from, or ""}, and for a picture that isn't
## the yard's: "width", "height" (384 each if not said) and "cut" (false: kept whole, not cut out on black;
## a planet's map).
func paint(_ask: Dictionary, _out_path: String) -> Dictionary:
	await get_tree().process_frame
	return {"ok": false, "path": "", "error": "no painter", "ms": 0}
