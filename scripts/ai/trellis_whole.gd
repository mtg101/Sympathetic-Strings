extends "res://scripts/ai/shaper.gd"
# gdlint: disable=max-line-length, max-returns
## The real whole shaper: TRELLIS.2 in ComfyUI (tools/made/trellis_api.json, WAISAD's recipe: its
## structure, shape and colours stages, remeshed to 20,000 faces and painted on its corners), cut down
## from WAISAD's scene_whole.gd. ComfyUI is the painter's (started with no window at the title screen:
## comfy_painter.gd); the picture's handed over through ComfyUI's input folder and the shape it saves is
## finished by the shape server's /whole: its colours as the game draws them, and turned nose first from the
## picture (TRELLIS.2 sets a thing square but at any quarter turn: its outline and colours fitted to the
## picture's, the nose the end toward the viewer, as Klein paints a ship from its front three-quarters).
## It has the card to itself (about 45 s with its load); unload moves its models off the card.

const RunLog = preload("res://scripts/util/run_log.gd")
const ComfyPainter = preload("res://scripts/ai/comfy_painter.gd")

const COMFY := "http://127.0.0.1:8188"
const SHAPES := "http://127.0.0.1:8199"
const RECIPE := "res://tools/made/trellis_api.json"
const COMFY_PATH := "res://tools/comfyui_path.txt"
## ComfyUI's subfolder for the shapes it saves, and the name the picture's handed over as.
const MADE := "strings_whole"
## How long ComfyUI may take to answer (it's started by the painter), and a whole shape to come.
const UP_SECONDS := 180
const WHOLE_SECONDS := 600

var _stops := 0
var _making := 0


func describe() -> String:
	return "trellis.2 (comfyui)"


func shape(stage: String, picture_path: String, out_path: String) -> Dictionary:
	var started := Time.get_ticks_msec()
	var was := _stops
	if stage != WHOLE:
		return _failed("TRELLIS.2 makes only the whole shape", started)
	if not FileAccess.file_exists(COMFY_PATH) or not FileAccess.file_exists(RECIPE):
		return _failed("no ComfyUI or TRELLIS.2 recipe (tools/comfyui_path.txt, %s)" % RECIPE, started)
	if not await _comfy_up(was):
		return _failed(STOPPED if _stops != was else "ComfyUI isn't answering", started)
	var comfy := FileAccess.get_file_as_string(COMFY_PATH).strip_edges()
	_making += 1
	var stem := "ship_%d_%d" % [Time.get_unix_time_from_system(), _making]
	var handed := comfy.path_join("ComfyUI/input/%s_%s.png" % [MADE, stem])
	if DirAccess.copy_absolute(ProjectSettings.globalize_path(picture_path), handed) != OK:
		return _failed("the picture couldn't be handed to ComfyUI", started)
	var recipe: Variant = JSON.parse_string(FileAccess.get_file_as_string(RECIPE))
	recipe["img"]["inputs"]["image"] = handed.get_file()
	recipe["save"]["inputs"]["filename_prefix"] = "%s/%s" % [MADE, stem]
	var sent := await _ask(HTTPClient.METHOD_POST, COMFY + "/prompt", JSON.stringify({"prompt": ComfyPainter.whole_numbers(recipe)}), 30.0)
	var queued: Variant = JSON.parse_string(sent["body"].get_string_from_utf8()) if sent["ok"] else null
	if not queued is Dictionary or not queued.has("prompt_id"):
		DirAccess.remove_absolute(handed)
		return _failed("ComfyUI didn't take TRELLIS.2 (%s: %s)" % [sent["error"], sent["body"].get_string_from_utf8().left(300)], started)
	var done := await _wait(str(queued["prompt_id"]), was, started)
	DirAccess.remove_absolute(handed)
	if done.has("error"):
		return _failed(str(done["error"]), started)
	return await _finish(comfy, stem, picture_path, out_path, started)


## ComfyUI's answer for this job once it's done ({"error"} if it failed, was stopped or took too long).
func _wait(id: String, was: int, started: int) -> Dictionary:
	while Time.get_ticks_msec() - started < WHOLE_SECONDS * 1000:
		await get_tree().create_timer(0.5).timeout
		if _stops != was:
			return {"error": STOPPED}
		var hist := await _ask(HTTPClient.METHOD_GET, COMFY + "/history/" + id, "", 10.0)
		var done: Variant = JSON.parse_string(hist["body"].get_string_from_utf8()) if hist["ok"] else null
		if not (done is Dictionary and done.has(id)):
			continue
		var status: Dictionary = done[id].get("status", {})
		if str(status.get("status_str", "")) != "success":
			return {"error": "TRELLIS.2 failed: %s" % str(status.get("messages", [])).right(300)}
		return done[id]
	return {"error": "no whole shape in %d s" % WHOLE_SECONDS}


## The shape ComfyUI saved, finished at out_path by the shape server (turned from its picture), ComfyUI's copy removed.
func _finish(comfy: String, stem: String, picture_path: String, out_path: String, started: int) -> Dictionary:
	var folder := comfy.path_join("ComfyUI/output").path_join(MADE)
	var newest := ""
	for file in DirAccess.get_files_at(folder):
		if file.begins_with(stem) and file.ends_with(".glb") and file > newest:
			newest = file
	if newest == "":
		return _failed("TRELLIS.2 saved no shape", started)
	DirAccess.make_dir_recursive_absolute(out_path.get_base_dir())
	var asked := await _ask(HTTPClient.METHOD_POST, SHAPES + "/whole", JSON.stringify({"made": folder.path_join(newest), "out": ProjectSettings.globalize_path(out_path), "picture": ProjectSettings.globalize_path(picture_path)}), 60.0)
	DirAccess.remove_absolute(folder.path_join(newest))
	var reply: Variant = JSON.parse_string(asked["body"].get_string_from_utf8()) if asked["ok"] else null
	if not (reply is Dictionary and reply.get("ok", false)):
		var said: String = str(reply.get("error", "")) if reply is Dictionary else str(asked["error"])
		return _failed("the whole shape couldn't be finished (%s)" % said, started)
	RunLog.write("whole_made", {"faces": reply.get("faces", 0), "turn": reply.get("turn", 0), "margin": reply.get("margin", 0), "from": reply.get("from", ""), "view_turn": reply.get("view_turn", 0), "view_tilt": reply.get("view_tilt", 0), "outline_fit": reply.get("outline_fit", 0), "perspective_margin": reply.get("perspective_margin", -1), "seconds": (Time.get_ticks_msec() - started) / 1000.0})
	return {"ok": true, "path": out_path, "error": "", "ms": Time.get_ticks_msec() - started}


## The whole shape stopped where it is (ComfyUI interrupted), and the wait for it ended at once.
func stop() -> void:
	_stops += 1
	_ask(HTTPClient.METHOD_POST, COMFY + "/interrupt", "{}", 5.0)


## TRELLIS.2's models moved off the card (kept in ordinary memory, as the painter's are); the makers wait for its answer.
func unload() -> void:
	await _ask(HTTPClient.METHOD_POST, COMFY + "/free", JSON.stringify({"unload_models": true, "free_memory": false}), 5.0)


func _comfy_up(was: int) -> bool:
	for _i in UP_SECONDS:
		if (await _ask(HTTPClient.METHOD_GET, COMFY + "/system_stats", "", 3.0))["ok"]:
			return true
		if _stops != was:
			return false
		await get_tree().create_timer(1.0).timeout
	return false


static func _failed(why: String, started: int) -> Dictionary:
	return {"ok": false, "path": "", "error": why, "ms": Time.get_ticks_msec() - started}


## An HTTP request: {"ok", "error", "body"}.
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
