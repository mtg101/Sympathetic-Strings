extends Node
## What every words model offers (from WAISAD's llm_backend.gd): a JSON reply to a chat, kept to a
## schema. FakeWords answers in code (tests, and the game until the real models come in); the real
## one (Ollama, qwen3.5:9b) comes in after the jump timing. Nodes, since requests and waits need the
## scene tree. Asked through Makers (makers.gd), which gives the card one heavy job at a time.
##
##   var reply := await words.ask_json(messages, schema)   # {ok, text, error, ms}

## The error of an ask that stop() cut short.
const STOPPED := "stopped"


## Stops what's being asked now: it comes back at once, not ok, its error STOPPED.
func stop() -> void:
	pass


## Lets the card go, for another model (Makers calls it when the card changes hands).
func unload() -> void:
	pass


## What this maker is loading or starting right now, for the loading badge ("" nothing).
func loading() -> String:
	return ""


## A short name for logs ("fake words", "ollama qwen3.5:9b").
func describe() -> String:
	return "none"


## A chat (Array of {role, content}) answered as JSON kept to the schema (its "title" says which question).
func ask_json(_messages: Array, _schema: Dictionary) -> Dictionary:
	await get_tree().process_frame
	return {"ok": false, "text": "", "error": "no words model", "ms": 0}
