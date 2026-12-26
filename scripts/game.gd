extends Node
## The game as a whole (the "Game" autoload): which game is open, saving it, and moving between the
## title screen, the yard and the system. Autosave, always (concept: "Games, saves and options"):
## the screens call save() as things happen, and closing the window saves before it quits.

const SaveStore = preload("res://scripts/save/save_store.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Settings = preload("res://scripts/settings.gd")
const PicturesStage = preload("res://scripts/yard/pictures_stage.gd")
const Hovers = preload("res://scripts/ui/hovers.gd")
const RunLog = preload("res://scripts/util/run_log.gd")
const ShipHum = preload("res://scripts/sound/ship_hum.gd")
const Chatterer = preload("res://scripts/crew/chatterer.gd")
const BackgroundQuiet = preload("res://scripts/sound/background_quiet.gd")
const Makers = preload("res://scripts/ai/makers.gd")
const ShipWorks = preload("res://scripts/ai/ship_works.gd")
const SystemWriter = preload("res://scripts/ai/system_writer.gd")
const Tunnel = preload("res://scripts/space/tunnel.gd")
const LoadingBadge = preload("res://scripts/ui/loading_badge.gd")
const OllamaWords = preload("res://scripts/ai/ollama_words.gd")
const ComfyPainter = preload("res://scripts/ai/comfy_painter.gd")
const TrellisShaper = preload("res://scripts/ai/trellis_shaper.gd")
const AceComposer = preload("res://scripts/ai/ace_composer.gd")
const ThemePlayer = preload("res://scripts/sound/theme_player.gd")

const TITLE := "res://scenes/title.tscn"
const YARD := "res://scenes/yard.tscn"
const SYSTEM := "res://scenes/system.tscn"
## The game's own keys and pad buttons, added at start (Godot's ui_* ones do the menus).
const INPUTS := {
	"system_map": {"key": KEY_M, "pad": JOY_BUTTON_BACK},
	"galaxy_map": {"key": KEY_G, "pad": JOY_BUTTON_Y},
	"camera_view": {"key": KEY_C, "pad": JOY_BUTTON_RIGHT_STICK},
	"ship_panel": {"key": KEY_S, "pad": JOY_BUTTON_X},
	"place_panel": {"key": KEY_P, "pad": JOY_BUTTON_LEFT_STICK},
	"jump": {"key": KEY_J, "pad": JOY_BUTTON_RIGHT_SHOULDER},
	"situation": {"key": KEY_T, "pad": JOY_BUTTON_LEFT_SHOULDER},
	"resonance": {"key": KEY_R, "pad": JOY_BUTTON_DPAD_UP},
	"log": {"key": KEY_L, "pad": JOY_BUTTON_DPAD_DOWN},
}

const SHOT_SECONDS := 4.0
## The hidden helper's PowerShell (_to_front): Alt down, the game's window to the front, Alt up.
const FRONT := ("$u = Add-Type -PassThru -Name W -Namespace Front -MemberDefinition '"
	+ "[DllImport(\"user32.dll\")] public static extern bool SetForegroundWindow(IntPtr h);"
	+ "[DllImport(\"user32.dll\")] public static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);';"
	+ " $u::keybd_event(0x12, 0, 0, [UIntPtr]::Zero); $u::SetForegroundWindow([IntPtr]%d) | Out-Null;"
	+ " $u::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)")
## Started with any of these (tools/launch_quietly.py's runs), the window stays where Windows put it.
const QUIET_ARGS := ["--behind", "--minimized", "--quiet"]

## The open game ({} on the title screen). A game with "demo" set (a scene run on its own) is never saved.
var current := {}
## The ship's channel kept going (the ship's AI and crew talking: crew/chatterer.gd).
var chatter: Chatterer
## The ship's hum, kept here so it carries on between screens (each screen says which hum: use()).
var hum: ShipHum
## The system's theme, its three parts (theme_player.gd): kept here so it plays on under the maps and the menu.
var theme_player: ThemePlayer
## The words model, painter and shaper, and the graphics card they share (makers.gd).
var makers: Makers
## The player's ship's 3D model being made (ship_works.gd), for the yard: nothing's shaped after launch.
var ship_works: ShipWorks
## The open journey's systems being written in words (system_writer.gd): kept here so it carries on.
var system_writer: SystemWriter
## The wormhole's tunnel, over every screen while a jump's under way (tunnel.gd).
var tunnel: Tunnel
## Whether the window's in front (quiet in the background: background_quiet.gd).
var in_front := true
var _launched_behind := false


func _ready() -> void:
	if under_test():
		use_test_folders()
	get_tree().auto_accept_quit = false  # (closing the window saves first: _notification)
	Settings.apply()
	add_child(Hovers.new())  # (every hover drawn as the game's own card)
	makers = Makers.new()
	add_child(makers)
	if wants_real_makers():
		# (TRELLIS.2 is in the painter's ComfyUI; ACE-Step behind the music server)
		makers.use(OllamaWords.new(), ComfyPainter.new(), TrellisShaper.new(), AceComposer.new())
		makers.call_deferred("start_up")  # (ComfyUI, the shape server and the music server started from the title screen: rule 2)
	add_child(LoadingBadge.new())  # (a model loading, shown on every screen)
	RunLog.write("makers", {"words": makers.words.describe(), "painter": makers.painter.describe(), "shaper": makers.shaper.describe(),
		"composer": makers.composer.describe()})
	ship_works = ShipWorks.new()
	add_child(ship_works)
	system_writer = SystemWriter.new()
	add_child(system_writer)
	chatter = Chatterer.new()
	chatter.on = not under_test()  # (a test of the chatter turns it on for itself)
	add_child(chatter)
	tunnel = Tunnel.new()
	add_child(tunnel)
	add_inputs()
	hum = ShipHum.new()
	add_child(hum)
	theme_player = ThemePlayer.new()
	add_child(theme_player)
	RunLog.write("started", {"version": ProjectSettings.get_setting("application/config/version", "")})
	var quiet := false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			_shoot.call_deferred(arg.trim_prefix("--shot="))
		quiet = quiet or arg in QUIET_ARGS or arg.begins_with("--shot=")
	if quiet:
		_launched_behind = true
		_set_front(false, "launched behind")
	elif DisplayServer.get_name() != "headless":
		restore_window()
		_to_front.call_deferred()


## Whether the real models make things (the 9B and Klein): played, yes; the tests (headless, gdUnit),
## Whether this is a test run (gdUnit's runner).
static func under_test() -> bool:
	for arg in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if arg.contains("GdUnitCmdTool"):
			return true
	return false


## A test run keeps its saves, yard pictures and settings in a folder of its own: the game shares
## user:// with the tests, and a test run while Russell played deleted his yard's pictures (24 Dec).
static func use_test_folders() -> void:
	SaveStore.home = "user://test/saves/"
	SaveStore.folder = SaveStore.home
	PicturesStage.home = "user://test/yard/"
	Settings.use_file("user://test/settings.cfg")


## GitHub's pictures (--shot=) and anything started with --fake keep the stand-ins, so they never need
## the graphics card or Ollama.
static func wants_real_makers() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	for arg in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if arg == "--fake" or arg.begins_with("--shot=") or arg.contains("GdUnitCmdTool"):
			return false
	return true


## Started by hand (F5, or the game itself), the window comes to the front. Windows only lets a
## program take the front if the one in front started it, and F5 starts Godot from VS Code's helper
## in the background, so asking alone is refused (and Godot can think it has the focus when it's
## behind). So: the window is made always on top for a moment, which Windows doesn't refuse, and put
## back (it stays in front of the others); then the focus is asked for, and if refused a hidden helper
## does the usual trick: holds Alt down for a moment (Windows counts that as the player at the
## keyboard), hands the front to the game's window, and lets Alt go (into the game, where it does
## nothing). If even that's refused, the taskbar flashes. Each step is in the run log (to_front).
func _to_front() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	DisplayServer.window_move_to_foreground()
	await get_tree().create_timer(0.6).timeout
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, false)
	RunLog.write("to_front", {"step": "on top, then asked", "focused": DisplayServer.window_is_focused()})
	if DisplayServer.window_is_focused() or OS.get_name() != "Windows":
		return
	var window := DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
	OS.create_process("powershell", ["-NoProfile", "-NonInteractive", "-WindowStyle", "Hidden", "-Command", FRONT % window])
	await get_tree().create_timer(4.0).timeout
	RunLog.write("to_front", {"step": "the Alt helper", "focused": DisplayServer.window_is_focused()})
	if not DisplayServer.window_is_focused():
		DisplayServer.window_request_attention()


## A picture of the screen a few seconds in, saved as a PNG, then the game quits (-- --shot=<file>):
## for looking at a screen from a run kept behind other windows (tools/launch_quietly.py --behind).
func _shoot(file: String) -> void:
	await get_tree().create_timer(SHOT_SECONDS).timeout
	await RenderingServer.frame_post_draw
	var picture := get_viewport().get_texture().get_image()
	var saved := picture.save_png(file)
	RunLog.write("shot", {"file": file, "error": saved})
	get_tree().quit()


## The game's own input actions, if they're not there yet.
static func add_inputs() -> void:
	for action in INPUTS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		var key := InputEventKey.new()
		key.physical_keycode = INPUTS[action]["key"]
		InputMap.action_add_event(action, key)
		var pad := InputEventJoypadButton.new()
		pad.button_index = INPUTS[action]["pad"]
		InputMap.action_add_event(action, pad)


## Starts a new game with the ship from the yard: a new galaxy from a new seed (so every play is
## different), saved at once. Returns it.
func new_game(ship: Dictionary, game_seed := -1) -> Dictionary:
	var used := game_seed if game_seed >= 0 else randi()
	var galaxy := Galaxy.make(used)
	current = SaveStore.new_game(ship, galaxy, Galaxy.start(galaxy))
	save()
	RunLog.write("new_game", {"id": current["id"], "seed": used, "ship": ship})
	return current


## Opens a saved game. False if it's gone or can't be read.
func open_game(id: String) -> bool:
	var game := SaveStore.load_game(id)
	if game.is_empty():
		RunLog.write("open_failed", {"id": id})
		return false
	current = game
	save()  # (stamps it as played last)
	RunLog.write("opened", {"id": id})
	return true


## Keeps the open game (nothing open, or a demo: nothing kept).
func save() -> void:
	if current.is_empty() or current.get("demo", false):
		return
	var done := SaveStore.save_game(current)
	if done != OK:
		push_warning("Couldn't save the game (error %d)" % done)
		RunLog.write("save_failed", {"id": current.get("id", ""), "error": done})


## Deletes a saved game and what was made for it.
func delete_game(id: String) -> bool:
	if str(current.get("id", "")) == id:
		current = {}
	RunLog.write("deleted", {"id": id})
	return SaveStore.delete_game(id)


## The open game's current system.
func system() -> Dictionary:
	if current.is_empty():
		return {}
	return current["galaxy"]["systems"].get(str(current["where"]["system"]), {})


func to_title() -> void:
	save()
	system_writer.stop()
	theme_player.stop()
	current = {}
	_go(TITLE)


func to_yard() -> void:
	save()
	theme_player.stop()
	current = {}
	_go(YARD)


func to_system() -> void:
	_go(SYSTEM)


## Saves and ends the game.
func quit() -> void:
	save()
	if DisplayServer.get_name() != "headless" and not _launched_behind and not under_test():
		remember_window()
	RunLog.write("quit", {})
	get_tree().quit()


## The window's size and place kept for next time (Russell, 24 Dec: the screen size saved between plays);
## a run started out of the way (tools/launch_quietly.py) leaves the player's own alone.
static func remember_window() -> void:
	var maximized := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MAXIMIZED
	Settings.change("window", "maximized", maximized)
	if not maximized and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
		Settings.change("window", "size", DisplayServer.window_get_size())
		Settings.change("window", "position", DisplayServer.window_get_position())


## The window as it was last left: maximized again, or its size and place (if that place is still on a
## screen: a screen unplugged since, and it's centred on this one instead).
static func restore_window() -> void:
	var kept_size: Vector2i = Settings.value("window", "size")
	if bool(Settings.value("window", "maximized")):
		if kept_size.x > 0:
			restore_size(kept_size, Settings.value("window", "position"))  # (its size for when it's un-maximized)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
	elif kept_size.x > 0:
		restore_size(kept_size, Settings.value("window", "position"))


static func restore_size(kept_size: Vector2i, at: Vector2i) -> void:
	DisplayServer.window_set_size(kept_size)
	for screen in DisplayServer.get_screen_count():
		if DisplayServer.screen_get_usable_rect(screen).grow(-40).has_point(at + Vector2i(40, 40)):
			DisplayServer.window_set_position(at)
			return
	var usable := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	DisplayServer.window_set_position(usable.position + Vector2i(Vector2(usable.size - kept_size) * 0.5))


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if BackgroundQuiet.coming_forward(_launched_behind, in_front):
			_set_front(true, "the first focus-out after launching behind: coming forward")
		else:
			_set_front(false, "focus out")
		_launched_behind = false
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_launched_behind = false
		_set_front(true, "focus in")


## A click or a key in the window: it's in front, whatever was thought.
func _input(event: InputEvent) -> void:
	if not in_front and BackgroundQuiet.proves_in_front(event):
		_set_front(true, "a click or key in the window")


## The window in front or behind: everything muted while it's behind, if quiet in the background's on.
func _set_front(front: bool, why: String) -> void:
	if front == in_front and front != Settings.behind:
		return
	in_front = front
	Settings.behind = not front
	Settings.apply()
	RunLog.write("sound_front", {"in_front": front, "why": why, "quiet": Settings.quiet_now()})


func _go(scene: String) -> void:
	get_tree().paused = false
	get_tree().call_deferred("change_scene_to_file", scene)
