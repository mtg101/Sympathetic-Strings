extends "res://scripts/ai/words.gd"
# gdlint: disable=max-line-length
## The real words model: qwen3.5:9b through Ollama's HTTP API (/api/chat, the schema as "format",
## which keeps the reply to it), cut down from WAISAD's ollama_backend.gd with its lessons: 127.0.0.1
## not localhost (Windows can try IPv6 first, and Ollama listens on IPv4), thinking off (Qwen3.5
## thinks by default: minutes a reply for little gain), a cap on a reply's tokens (a runaway is cut
## off, not waited on), and stop() hanging up, which Ollama takes as a stop.

const RunLog = preload("res://scripts/util/run_log.gd")

var server := "http://127.0.0.1:11434"
var model := "qwen3.5:9b"
## How long Ollama keeps it loaded after a request, if nothing else wants the card first (makers.gd
## unloads it when the painter takes the card: the two don't fit together).
var keep_alive := "30m"
## The first ask loads the model (12 to 20 s in the jump timing): long enough for that.
var chat_seconds := 90.0
var options := {"temperature": 0.7, "seed": 1}
## The yard's questions are tiny (a colour from a list): far under this.
var reply_tokens := 512
var _flying: Array = []
## Whether the model's been answering since this game last let it go (false: the next ask loads it).
var _warm := false
var _loading := false


func describe() -> String:
	return "ollama %s" % model


## The ask that loads the model (12 to 20 s) is "loading" for the badge; the answer itself is under a second.
func loading() -> String:
	return "Loading the words model" if _loading else ""


func ask_json(messages: Array, schema: Dictionary) -> Dictionary:
	var started := Time.get_ticks_msec()
	var body := {"model": model, "messages": messages, "format": schema, "stream": false, "think": false, "keep_alive": keep_alive,
		"options": options.merged({"num_predict": reply_tokens}, true)}
	_loading = not _warm
	var reply := await _post("/api/chat", body, chat_seconds)
	_loading = false
	_warm = reply["ok"]
	var ms := Time.get_ticks_msec() - started
	if not reply["ok"]:
		return {"ok": false, "text": "", "error": reply["error"], "ms": ms}
	var data: Variant = reply["data"]
	if not (data is Dictionary) or not (data.get("message", null) is Dictionary):
		return {"ok": false, "text": "", "error": "Ollama sent back something unexpected.", "ms": ms}
	var text := str(data["message"].get("content", ""))
	if str(data.get("done_reason", "")) == "length":
		RunLog.write("runaway", {"tokens": reply_tokens, "ms": ms, "start": text.left(200)})
		return {"ok": false, "text": text, "error": "The reply ran on past %d tokens." % reply_tokens, "ms": ms}
	return {"ok": true, "text": text, "error": "", "ms": ms}


## Every request in flight dropped and answered at once as STOPPED (Ollama stops when its asker hangs up).
func stop() -> void:
	for http: HTTPRequest in _flying.duplicate():
		http.set_meta(STOPPED, true)
		http.cancel_request()
		http.request_completed.emit(HTTPRequest.RESULT_REQUEST_FAILED, 0, PackedStringArray(), PackedByteArray())


## Lets the card go (keep_alive 0 unloads it); the makers wait for its answer.
func unload() -> void:
	_warm = false
	await _post("/api/generate", {"model": model, "keep_alive": 0}, 10.0)


## A POST to Ollama: {"ok", "data" (the parsed reply), "error"}.
func _post(path: String, body: Dictionary, seconds: float) -> Dictionary:
	var http := HTTPRequest.new()
	http.timeout = seconds
	add_child(http)
	var err := http.request(server + path, PackedStringArray(["Content-Type: application/json"]), HTTPClient.METHOD_POST, JSON.stringify(body, "", false))
	if err != OK:
		http.queue_free()
		return {"ok": false, "data": null, "error": "Couldn't start the request (Godot error %d)." % err}
	_flying.append(http)
	var result: Array = await http.request_completed
	_flying.erase(http)
	http.queue_free()
	if http.has_meta(STOPPED):
		return {"ok": false, "data": null, "error": STOPPED}
	var text := (result[3] as PackedByteArray).get_string_from_utf8()
	var data: Variant = JSON.parse_string(text) if text != "" else null
	if int(result[0]) != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "data": null, "error": _describe_result(int(result[0]), seconds)}
	if int(result[1]) != 200:
		var detail := str(data["error"]) if data is Dictionary and data.has("error") else text
		return {"ok": false, "data": data, "error": "Ollama said no (HTTP %d): %s" % [int(result[1]), detail]}
	return {"ok": true, "data": data, "error": ""}


func _describe_result(result: int, seconds: float) -> String:
	match result:
		HTTPRequest.RESULT_CANT_CONNECT, HTTPRequest.RESULT_CONNECTION_ERROR, HTTPRequest.RESULT_CANT_RESOLVE:
			return "can't reach Ollama at %s: is it running?" % server
		HTTPRequest.RESULT_TIMEOUT:
			return "Ollama took longer than %d s" % int(seconds)
	return "the request to Ollama failed (result %d)" % result
