extends Node
## What every composer offers: a system's theme made a part at a time, each part its own sound file
## (concept: "Themes"). The real one is ACE-Step's base model behind the music server (ace_composer.gd),
## the card to itself; FakeComposer makes stand-ins in code. Asked through Makers (makers.gd).
##
##   var made := await composer.compose(SystemTheme.ask(sys, "user://saves/x_made", "s3"))
##   # {ok, files: {"low": path, "middle": path, "high": path}, error, ms}

const STOPPED := "stopped"


func stop() -> void:
	pass


## What this maker is loading or starting right now, for the loading badge ("" nothing).
func loading() -> String:
	return ""


## Lets the card go, for another model (Makers calls it when the card changes hands).
func unload() -> void:
	pass


func describe() -> String:
	return "none"


## ask as theme.gd's: {out, name, seconds, bpm, key, seed, parts: [{part, track, words}]}.
func compose(_ask: Dictionary) -> Dictionary:
	await get_tree().process_frame
	return {"ok": false, "files": {}, "error": "no composer", "ms": 0}
