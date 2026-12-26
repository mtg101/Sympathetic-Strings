extends CanvasLayer
## The wormhole's tunnel (Game's child: Game.tunnel; concept: "The jump, first build"): while the next system's
## made, the screen falls through a tunnel (tunnel.gdshader), the hum strains, and the ship's line or two show
## one after another. The tube bends as it goes, and the player turns and rolls the view as they fall (drag, the
## arrow keys or the pad's right stick; Q and E or the triggers), the view only: nothing's steered. On Game, above every screen,
## so it stays up while the system scene is changed beneath it.
##
##   Game.tunnel.start(lines)
##   var seconds := await Game.tunnel.through(func() -> bool: return made)   # least to most seconds (jump.gd)
##   ... the new system opened ...
##   Game.tunnel.finish()
##
## To look at wormholes without playing to them: -- --tunnel=7 opens seed 7's first wormhole over whatever
## screen starts, N the next seed's, B the one before, O the next way of opening it (a ship's own:
## tunnel_take.gd); its settings in the corner. Never in a played game.

const ChannelPanel = preload("res://scripts/system/channel_panel.gd")
const Crew = preload("res://scripts/crew/crew.gd")
const Style = preload("res://scripts/ui/style.gd")
const Jump = preload("res://scripts/galaxy/jump.gd")
const TunnelTake = preload("res://scripts/ship/tunnel_take.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Settings = preload("res://scripts/settings.gd")
const TUNNEL := preload("res://shaders/tunnel.gdshader")

const FADE_IN := 0.6  # seconds
const FADE_OUT := 0.9
const LINE_SECONDS := 3.2  # each of the ship's lines on screen
const LOOK_MOST := 0.45  # how far the view turns from straight ahead, in screen heights
const KEY_TURN := 0.5  # screen heights a second, held
const KEY_ROLL := 1.2  # radians a second, held
const DRAG_TURN := 0.0016  # screen heights a pixel dragged
const CALM_TWIST := 0.4  # what's left of the twist with the calmer wormhole on (and no bend at all)
const OPEN_SECONDS := 1.6  # a ship's own way of opening a wormhole, start to wide open (tunnel_take.gd)
const HINT := "Look round: drag, the arrow keys or the right stick · Roll: Q and E, or the triggers"

## Whether a jump's under way (from start to the end of finish).
var active := false
var screen: ColorRect
var said: Label
## The ship's channel, shown through the jump (channel_panel.gd): the ship's own lines go onto it too.
var channel: ChannelPanel
## How long the jump's taken so far, in the corner (Russell, 25 Dec: to see how long jumps take).
var clock: Label
## How to look round, at the top left.
var hint: Label
## The player's view: turned from straight ahead (screen heights; y down) and rolled (radians).
var look := Vector2.ZERO
var roll := 0.0
## The seed of the wormhole being looked at with --tunnel=; -1 in a played game.
var trying := -1
var _dragging := false
var _look: ShaderMaterial
var _fade := 0.0
var _fade_to := 0.0
var _lines: Array = []
var _line_left := 0.0
var _started := 0
var _open := 1.0  # how far open the wormhole is (1 wide open), for a ship's own way of opening it
var _opening := 0
var _sound := ""  # what the hum does on the way through (tunnel_take.gd's SOUNDS; "" as it comes)
var _in_for := 0.0  # seconds in this tunnel
var _try_opening := 0  # the way of opening being looked at with --tunnel= (O steps through them)


func _init() -> void:
	name = "Tunnel"
	layer = 89  # (over every screen, the loading badge (90) still over it)
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	screen = ColorRect.new()
	screen.name = "Screen"
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_STOP  # (nothing clicked through it mid-jump)
	_look = ShaderMaterial.new()
	_look.shader = TUNNEL
	_look.set_shader_parameter("colour", Style.COOL)
	screen.material = _look
	add_child(screen)
	said = Style.label("", 24, Style.WORDS)
	said.name = "Said"
	said.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	said.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	said.offset_left = -520
	said.offset_right = 520
	said.offset_top = -170
	said.offset_bottom = -110
	add_child(said)
	said.visible = false  # (its lines are read on the ship's channel now, top left, with the crew's)
	clock = Style.label("", 18, Style.MUTED)
	clock.name = "Clock"
	clock.autowrap_mode = TextServer.AUTOWRAP_OFF  # (the style wraps; with no width of its own it wrapped a letter a line)
	clock.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 28)
	clock.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(clock)
	hint = Style.label(HINT, 14, Style.MUTED)
	hint.name = "Hint"
	hint.autowrap_mode = TextServer.AUTOWRAP_OFF
	hint.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE, 28)
	add_child(hint)
	channel = ChannelPanel.new()
	add_child(channel)
	channel.set_anchors_preset(Control.PRESET_LEFT_WIDE)  # (top left under the hint, down to where a system's ends)
	channel.offset_left = 28
	channel.offset_top = 64
	channel.offset_right = 28 + ChannelPanel.WIDTH
	channel.offset_bottom = -70
	screen.gui_input.connect(_on_screen_input)
	visible = false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--tunnel="):
			try_out.call_deferred(int(arg.trim_prefix("--tunnel=")))


## Into the tunnel: it fades in, or opens as this ship opens them, the hum strains, and the ship's lines begin.
## its: this wormhole's own look (jump.gd's tunnel_look), as the ship takes it (tunnel_take.gd's applied: its
## "opening" and "sound" too); {} the plain one. The view starts straight ahead and level.
func start(lines: Array, its := {}) -> void:
	_look.set_shader_parameter("colour", its.get("colour", Style.COOL))
	_look.set_shader_parameter("throat_colour", its.get("throat", Style.COOL.lerp(Color.WHITE, 0.4)))
	_look.set_shader_parameter("speed", float(its.get("speed", 1.6)))
	var calm := bool(Settings.value("view", "calm_wormhole"))  # (for anyone the bending makes queasy)
	_look.set_shader_parameter("twist_rate", float(its.get("twist", 0.25)) * (CALM_TWIST if calm else 1.0))
	_look.set_shader_parameter("fineness", float(its.get("fineness", 3.0)))
	_look.set_shader_parameter("rings", float(its.get("rings", 0.0)))
	_look.set_shader_parameter("bend", 0.0 if calm else float(its.get("bend", 0.0)))
	_look.set_shader_parameter("bend_rate", float(its.get("bend_rate", 0.4)))
	_look.set_shader_parameter("bend_seed", float(its.get("bend_seed", 0.0)))
	_look.set_shader_parameter("shift_colour", its.get("shift_colour", Style.COOL))
	_look.set_shader_parameter("shift", float(its.get("shift", 0.0)))
	_look.set_shader_parameter("sparks", float(its.get("sparks", 0.0)))
	_look.set_shader_parameter("coils", float(its.get("coils", 0.0)))
	_look.set_shader_parameter("sides", float(its.get("sides", 0.0)))
	_opening = int(its.get("opening", 0))
	_sound = str(its.get("sound", ""))
	_open = 0.0 if _opening > 0 else 1.0
	_in_for = 0.0
	if _opening > 0:
		_fade = 1.0  # (its own opening shows it, not the fade)
	_look.set_shader_parameter("opening", _opening)
	_look.set_shader_parameter("open", _open)
	look = Vector2.ZERO
	roll = 0.0
	_dragging = false
	active = true
	visible = true
	_fade_to = 1.0
	_lines = lines.duplicate()
	_line_left = 0.0
	said.text = ""
	channel.refill()
	_started = Time.get_ticks_msec()
	Game.hum.strain = 1.0


## Shows a seed's first wormhole (the one out of its home system) to look at, with what code rolled for it.
func try_out(game_seed: int) -> void:
	trying = maxi(game_seed, 0)
	var galaxy := Galaxy.make(trying)
	var home: Dictionary = galaxy["systems"]["s0"]
	var its := Jump.tunnel_look(galaxy, home, galaxy["systems"][Jump.through(galaxy, home, "w1")])
	its["opening"] = _try_opening
	start([], its)
	Game.hum.strain = 0.0  # (looking, not jumping)
	var rolled := []
	for part in ["speed", "twist", "fineness", "rings", "bend", "bend_rate", "shift", "sparks", "coils", "sides"]:
		rolled.append("%s %s" % [part, snappedf(float(its[part]), 0.01)])
	var way: String = TunnelTake.OPENINGS.find_key(_try_opening)
	hint.text = "Seed %d (N next, B back) · opening %s (O the next way of opening) · %s\n%s" % [trying, way, " · ".join(rolled), HINT]


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if trying >= 0 and key != null and key.pressed and not key.echo and key.physical_keycode in [KEY_N, KEY_B]:
		try_out(trying + (1 if key.physical_keycode == KEY_N else -1))
	elif trying >= 0 and key != null and key.pressed and not key.echo and key.physical_keycode == KEY_O:
		_try_opening = (_try_opening + 1) % TunnelTake.OPENINGS.size()
		try_out(trying)


## Waits in the tunnel until made() says the new system's made (after the least time), or the most time's
## up whatever's made: the seconds it took.
func through(made: Callable) -> float:
	var seconds := 0.0
	while not ((seconds >= Jump.LEAST_SECONDS and made.call()) or seconds >= Jump.MOST_SECONDS):
		await get_tree().process_frame
		seconds = (Time.get_ticks_msec() - _started) / 1000.0
	return seconds


## Out of the tunnel: it fades away and the hum eases back.
func finish() -> void:
	_fade_to = 0.0
	clock.text = "Through in %d s" % int((Time.get_ticks_msec() - _started) / 1000.0)
	_lines = []
	Game.hum.strain = 0.0


## How hard the hum strains so far into a trip, for each way a ship's hum takes a wormhole (1 the plain strain).
static func strain_at(sound: String, seconds: float) -> float:
	match sound:
		"rising":
			return lerpf(0.3, 1.5, clampf(seconds / 20.0, 0.0, 1.0))
		"falling":
			return lerpf(0.4, -0.7, clampf(seconds / 12.0, 0.0, 1.0))
		"wavering":
			return 0.8 + 0.6 * sin(seconds * 1.7)
		"hushed":
			return 0.2
	return 1.0


## Turns the view (screen heights: right and down are positive), no further than LOOK_MOST from straight ahead.
func turn_view(by: Vector2) -> void:
	look = (look + by).limit_length(LOOK_MOST)


## Rolls the view (radians, clockwise positive), as far round as the player likes.
func roll_view(by: float) -> void:
	roll = wrapf(roll + by, -PI, PI)


## A drag on the tunnel pulls the view with it, at the player's own turning speed, up and down swapped if they've asked.
func _on_screen_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		_dragging = (event as InputEventMouseButton).pressed
	elif event is InputEventMouseMotion and _dragging and _fade_to > 0.0:
		var pulled := (event as InputEventMouseMotion).relative * -DRAG_TURN * float(Settings.value("view", "turn_speed"))
		turn_view(Vector2(pulled.x, _up_down(pulled.y)))


func _up_down(y: float) -> float:
	return -y if bool(Settings.value("view", "invert_y")) else y


## The keys and the pad, held: the arrows or the right stick turn, Q and E or the triggers roll.
func _look_round(delta: float) -> void:
	var by := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if by.length() < 0.2:
		by = Vector2.ZERO
	by.x += float(Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_LEFT))
	by.y += float(Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_UP))
	if by != Vector2.ZERO:
		by *= KEY_TURN * delta * float(Settings.value("view", "turn_speed"))
		turn_view(Vector2(by.x, _up_down(by.y)))
	var rolling := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
	if absf(rolling) < 0.1:
		rolling = 0.0
	rolling += float(Input.is_physical_key_pressed(KEY_E)) - float(Input.is_physical_key_pressed(KEY_Q))
	if rolling != 0.0:
		roll_view(rolling * KEY_ROLL * delta)


func _process(delta: float) -> void:
	if not visible:
		return
	if _fade_to > 0.0:
		_look_round(delta)
	_look.set_shader_parameter("look", look)
	_look.set_shader_parameter("roll", roll)
	_fade = move_toward(_fade, _fade_to, delta / (FADE_IN if _fade_to > _fade else FADE_OUT))
	_look.set_shader_parameter("fade", _fade)
	_open = move_toward(_open, 1.0, delta / OPEN_SECONDS)
	_look.set_shader_parameter("open", _open)
	_in_for += delta
	if _fade_to > 0.0 and trying < 0:
		Game.hum.strain = strain_at(_sound, _in_for)
	var view := get_viewport().get_visible_rect().size
	_look.set_shader_parameter("aspect", Vector2(view.x / maxf(view.y, 1.0), 1.0))
	if _fade_to > 0.0 and trying < 0:
		clock.text = "In the wormhole · %d s" % int((Time.get_ticks_msec() - _started) / 1000.0)
	clock.modulate.a = _fade
	channel.modulate.a = _fade
	hint.modulate.a = _fade * 0.8
	_line_left -= delta
	if _line_left <= 0.0:
		said.text = str(_lines.pop_front()) if not _lines.is_empty() else ""
		if said.text != "" and trying < 0:
			Game.chatter.post(Crew.SHIP, said.text)  # (kept on the channel, as everything the ship says is)
		_line_left = LINE_SECONDS
	said.modulate.a = _fade * clampf(_line_left / 0.5, 0.0, 1.0) * clampf((LINE_SECONDS - _line_left) / 0.4, 0.0, 1.0)
	if _fade <= 0.0 and _fade_to <= 0.0:
		visible = false
		active = false
