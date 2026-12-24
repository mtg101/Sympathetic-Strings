extends "res://scripts/ai/painter.gd"
# gdlint: disable=max-line-length, max-returns
## The real painter: FLUX.2 Klein 4B in ComfyUI (tools/made/klein_api.json: Klein and its text encoder
## at 4 bits through ComfyUI-GGUF, 384 px, 2 steps), cut down from WAISAD's scene_maker.gd. ComfyUI is
## started with no window as the game starts (and warmed up: Makers.warm_up), if it isn't answering
## already, and stopped when the game ends (only if this game started it). Beside the 9B on the card, its models are moved off
## after each picture (24 Dec: kept loaded, the card filled and 1.3 GB spilled into ordinary memory).
##
## A change to a picture is painted fresh from the prompt with the change added and a new seed: the
## workflow doesn't start from a picture yet (Klein can edit from a reference: a later step).

## Starting: ComfyUI's up (or couldn't be started).
signal got_ready

const RunLog = preload("res://scripts/util/run_log.gd")

const COMFY := "http://127.0.0.1:8188"
const WORKFLOW := "res://tools/made/klein_api.json"
const COMFY_PATH := "res://tools/comfyui_path.txt"
## KTBT's and WAISAD's switches for ComfyUI beside Ollama on a 12 GB card, with 3 GB kept spare, and each
## model moved off the card once used (--disable-smart-memory): Klein and its text encoder take turns, so
## painting peaks about 3.4 GB, not 6. Kept loaded instead (1.3 s a picture), Klein, its encoder and the 9B
## filled the 12 GB card and spilled 1.3 GB into ordinary memory (Russell saw it, 24 Dec); this way about
## 2.8 s a picture, 5.5 s for a new prompt's first (llm-tuning.md, the odd-shapes runs).
const SWITCHES := ["--disable-dynamic-vram", "--disable-pinned-memory", "--reserve-vram", "3.0", "--cache-lru", "150", "--disable-smart-memory"]
## How long ComfyUI may take to start, and a picture to come.
const START_SECONDS := 180
const PAINT_SECONDS := 300
## The warm-up picture's width and height (pixels).
const WARM_UP_SIZE := 64

## Why it can't paint ("" while it can): ComfyUI couldn't be found or started.
var broken := ""
var _pid := 0
var _starting := false
var _stops := 0
var _warming := false


func _init() -> void:
	wants_warm_up = true  # (its first job reads Klein and its encoder off the disk: 17.5 s in the game, 24 Dec)


func describe() -> String:
	return "klein (comfyui)"


## Whether ComfyUI's being started now (the working bar says so: the first picture waits for it).
func is_starting() -> bool:
	return _starting


func loading() -> String:
	if _starting:
		return "Starting the painter"
	return "Warming up the painter" if _warming else ""


## ComfyUI answering, started if need be: "" when it is, else why not. Called as the game starts
## (and again as the yard opens), so its 20 s start is over before anyone paints (rule 2).
func get_ready() -> String:
	if _starting:
		await got_ready
		return broken
	if broken != "" or await _up():
		return broken
	_starting = true
	broken = await _start()
	_starting = false
	got_ready.emit()
	return broken


func paint(ask_for: Dictionary, out_path: String) -> Dictionary:
	_warming = bool(ask_for.get("warm_up", false))
	var made := await _paint(ask_for, out_path)
	_warming = false
	return made


func _paint(ask_for: Dictionary, out_path: String) -> Dictionary:
	var started := Time.get_ticks_msec()
	var was := _stops
	var why := await get_ready()
	if why != "":
		return {"ok": false, "path": "", "error": why, "ms": Time.get_ticks_msec() - started}
	var flow: Variant = JSON.parse_string(FileAccess.get_file_as_string(WORKFLOW))
	if not flow is Dictionary:
		return {"ok": false, "path": "", "error": "no workflow", "ms": Time.get_ticks_msec() - started}
	flow["76"]["inputs"]["value"] = str(ask_for.get("prompt", ""))
	flow["77:86"]["inputs"]["noise_seed"] = int(ask_for.get("seed", 1))
	flow["78"]["inputs"]["filename_prefix"] = "strings_yard"
	if _warming:
		flow["77:84"]["inputs"]["value"] = WARM_UP_SIZE  # (a tiny picture: every model loaded, little painting)
		flow["77:85"]["inputs"]["value"] = WARM_UP_SIZE
	var sent := await _ask(HTTPClient.METHOD_POST, COMFY + "/prompt", JSON.stringify({"prompt": whole_numbers(flow)}), 30.0)
	var queued: Variant = JSON.parse_string(sent["body"].get_string_from_utf8()) if sent["ok"] else null
	if not queued is Dictionary or not queued.has("prompt_id"):
		return {"ok": false, "path": "", "error": "ComfyUI didn't take it (%s)" % sent["error"], "ms": Time.get_ticks_msec() - started}
	var id := str(queued["prompt_id"])
	while Time.get_ticks_msec() - started < PAINT_SECONDS * 1000:
		await get_tree().create_timer(0.25).timeout
		if _stops != was:
			return {"ok": false, "path": "", "error": STOPPED, "ms": Time.get_ticks_msec() - started}
		var hist := await _ask(HTTPClient.METHOD_GET, COMFY + "/history/" + id, "", 10.0)
		var done: Variant = JSON.parse_string(hist["body"].get_string_from_utf8()) if hist["ok"] else null
		if not (done is Dictionary and done.has(id)):
			continue
		var images: Array = done[id].get("outputs", {}).get("78", {}).get("images", [])
		if images.is_empty():
			return {"ok": false, "path": "", "error": "ComfyUI made no picture", "ms": Time.get_ticks_msec() - started}
		var image: Dictionary = images[0]
		var got := await _ask(HTTPClient.METHOD_GET, "%s/view?filename=%s&subfolder=%s&type=%s" % [COMFY, str(image["filename"]).uri_encode(), str(image["subfolder"]).uri_encode(), str(image["type"])], "", 60.0)
		if not got["ok"]:
			return {"ok": false, "path": "", "error": "the picture couldn't be fetched", "ms": Time.get_ticks_msec() - started}
		DirAccess.make_dir_recursive_absolute(out_path.get_base_dir())
		var file := FileAccess.open(out_path, FileAccess.WRITE)
		if file == null:
			return {"ok": false, "path": "", "error": "couldn't save the picture", "ms": Time.get_ticks_msec() - started}
		file.store_buffer(got["body"])
		file.close()
		return {"ok": true, "path": out_path, "error": "", "ms": Time.get_ticks_msec() - started}
	return {"ok": false, "path": "", "error": "no picture in %d s" % PAINT_SECONDS, "ms": Time.get_ticks_msec() - started}


## What's painting now stopped (ComfyUI interrupted), and the wait for it ended at once.
func stop() -> void:
	_stops += 1
	_ask(HTTPClient.METHOD_POST, COMFY + "/interrupt", "{}", 5.0)


## Lets the card go (ComfyUI moves its models off it, keeping them in ordinary memory), not waited for.
func unload() -> void:
	_ask(HTTPClient.METHOD_POST, COMFY + "/free", JSON.stringify({"unload_models": true, "free_memory": false}), 5.0)  # (free_memory would drop its copy in ordinary memory too: read off the disk again)


func _exit_tree() -> void:
	if _pid > 0 and OS.is_process_running(_pid):
		OS.kill(_pid)
		RunLog.write("painter_stopped", {"pid": _pid})


func _up() -> bool:
	return (await _ask(HTTPClient.METHOD_GET, COMFY + "/system_stats", "", 3.0))["ok"]


## ComfyUI started with no window (python with no console), waited for: "" when it answers.
func _start() -> String:
	if not FileAccess.file_exists(COMFY_PATH):
		return "no ComfyUI (tools/comfyui_path.txt)"
	var comfy := FileAccess.get_file_as_string(COMFY_PATH).strip_edges()
	var python := comfy.path_join("python_embeded/python.exe")
	if not FileAccess.file_exists(python):
		return "%s isn't there" % python
	_pid = OS.create_process(python, ["-s", comfy.path_join("ComfyUI/main.py"), "--windows-standalone-build", "--disable-auto-launch"] + SWITCHES, false)
	if _pid <= 0:
		return "couldn't start ComfyUI"
	RunLog.write("painter_started", {"pid": _pid})
	for _i in START_SECONDS:
		await get_tree().create_timer(1.0).timeout
		if not OS.is_process_running(_pid):
			return "ComfyUI stopped as it started"
		if await _up():
			return ""
	return "ComfyUI didn't answer in %d s" % START_SECONDS


## Godot reads every JSON number as a float; ComfyUI wants its links and counts as whole numbers.
static func whole_numbers(value: Variant) -> Variant:
	if value is Dictionary:
		var out := {}
		for key: Variant in value:
			out[key] = whole_numbers(value[key])
		return out
	if value is Array:
		return (value as Array).map(whole_numbers)
	if value is float and value == floorf(value) and absf(value) < 1e15:
		return int(value)
	return value


## An HTTP request to ComfyUI: {"ok", "error", "body"}.
func _ask(method: int, url: String, body: String, timeout: float) -> Dictionary:
	var req := HTTPRequest.new()
	req.timeout = timeout
	add_child(req)
	var err := req.request(url, ["Content-Type: application/json"], method, body)
	if err != OK:
		req.queue_free()
		return {"ok": false, "error": "request failed (%d)" % err, "body": PackedByteArray()}
	var got: Array = await req.request_completed
	req.queue_free()
	return {"ok": int(got[0]) == HTTPRequest.RESULT_SUCCESS and int(got[1]) == 200, "error": "result %d, code %d" % [got[0], got[1]], "body": got[3]}
