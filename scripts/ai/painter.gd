extends Node
## What every painter offers: one picture from words, written to a PNG file. FakePainter draws a
## placeholder in code; the real one (FLUX.2 Klein through ComfyUI) comes in after the jump timing.
## Asked through Makers (makers.gd), one picture at a time.
##
##   var made := await painter.paint({"prompt": "...", "seed": 3}, "user://yard/picture_1.png")
##   # {ok, path, error, ms}

const STOPPED := "stopped"

## Whether its first picture is slow (a server's first job, its models read off the disk): Makers
## then paints one tiny throwaway picture as the game starts (warm_up), so the player's first isn't.
var wants_warm_up := false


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


## ask: {"prompt": words, "seed": int, "reference": a PNG to start from, or "", "warm_up": true for the
## throwaway first picture (tiny)}.
func paint(_ask: Dictionary, _out_path: String) -> Dictionary:
	await get_tree().process_frame
	return {"ok": false, "path": "", "error": "no painter", "ms": 0}
