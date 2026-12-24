extends "res://scripts/ai/words.gd"
## The fake words model (from WAISAD's fake_backend.gd, cut to what's needed): answers in code, the
## same input always the same reply, so the game and its tests run with no graphics card or Ollama.
## Each question is told apart by its schema's "title". A reply comes, in order, from:
##   1. scripted: a test's replies, first in first out (bad JSON, refusals);
##   2. answers[title]: a Callable(messages, schema) -> Variant (a test's own answer to that question);
##   3. the game's own questions read in code (fake_readings.gd: the picture's background);
##   4. otherwise every field the schema asks for, empty ('' for words, 0, false, the first choice).
## Every reply is shaped to the schema, as Ollama's is. Takes its time (fake_time.gd).

const FakeTime = preload("res://scripts/ai/fake_time.gd")
const FakeReadings = preload("res://scripts/ai/fake_readings.gd")

## A test's own replies (texts), used before anything else, first in first out.
static var scripted: Array = []
## {title: Callable(messages, schema) -> Variant}: how each question the game asks is answered.
static var answers := {}

## Every question asked, in order: {"title", "messages"} (tests read what the model was told).
var asked: Array = []
var loaded := false
var _stops := 0
var _loading := false


func describe() -> String:
	return "fake words"


func loading() -> String:
	return "Loading the words model" if _loading else ""


func unload() -> void:
	loaded = false


func stop() -> void:
	_stops += 1


func ask_json(messages: Array, schema: Dictionary) -> Dictionary:
	var started := Time.get_ticks_msec()
	var was := _stops
	var stopped := func() -> bool: return _stops != was
	var title := str(schema.get("title", ""))
	asked.append({"title": title, "messages": messages.duplicate(true)})
	if not loaded:
		_loading = true
		var got := await FakeTime.pause(self, "load_words", stopped)
		_loading = false
		if not got:
			return {"ok": false, "text": "", "error": STOPPED, "ms": Time.get_ticks_msec() - started}
		loaded = true
	if not await FakeTime.pause(self, "words", stopped):
		return {"ok": false, "text": "", "error": STOPPED, "ms": Time.get_ticks_msec() - started}
	var text := ""
	if not scripted.is_empty():
		text = str(scripted.pop_front())
	elif answers.has(title):
		text = JSON.stringify(shaped((answers[title] as Callable).call(messages, schema), schema), "", false)
	else:
		var read: Variant = FakeReadings.answer(title, messages)
		text = JSON.stringify(shaped(read if read != null else {}, schema), "", false)
	return {"ok": true, "text": text, "error": "", "ms": Time.get_ticks_msec() - started}


## An answer as Ollama shapes it to the schema: every field the schema requires is there, an empty
## one where the answer doesn't say, down through objects and arrays.
static func shaped(answer: Variant, schema: Dictionary) -> Variant:
	if answer is Dictionary and schema.get("type", "") == "object":
		var out: Dictionary = (answer as Dictionary).duplicate(true)
		var props: Dictionary = schema.get("properties", {})
		for key in schema.get("required", []):
			if not out.has(key) and props.has(key):
				out[key] = empty(props[key])
		for key in out:
			if props.has(key):
				out[key] = shaped(out[key], props[key])
		return out
	if answer is Array and schema.get("type", "") == "array" and schema.get("items", {}) is Dictionary:
		return (answer as Array).map(func(each: Variant) -> Variant: return shaped(each, schema["items"]))
	return answer


## What an empty answer to this part of a schema is.
static func empty(schema: Dictionary) -> Variant:
	var choices: Variant = schema.get("enum", [])
	if choices is Array and not (choices as Array).is_empty():
		return choices[0]
	match str(schema.get("type", "")):
		"object":
			return shaped({}, schema)
		"array":
			return []
		"number", "integer":
			return schema.get("minimum", 0)
		"boolean":
			return false
	return ""
