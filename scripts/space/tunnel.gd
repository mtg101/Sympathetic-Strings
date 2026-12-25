extends CanvasLayer
## The wormhole's tunnel (Game's child: Game.tunnel; concept: "The jump, first build"): while the next system's
## made, the screen falls through a tunnel (tunnel.gdshader), the hum strains, and the ship's line or two show
## one after another. On Game, above every screen, so it stays up while the system scene is changed beneath it.
##
##   Game.tunnel.start(lines)
##   var seconds := await Game.tunnel.through(func() -> bool: return made)   # least to most seconds (jump.gd)
##   ... the new system opened ...
##   Game.tunnel.finish()

const Style = preload("res://scripts/ui/style.gd")
const Jump = preload("res://scripts/galaxy/jump.gd")
const TUNNEL := preload("res://shaders/tunnel.gdshader")

const FADE_IN := 0.6  # seconds
const FADE_OUT := 0.9
const LINE_SECONDS := 3.2  # each of the ship's lines on screen

## Whether a jump's under way (from start to the end of finish).
var active := false
var screen: ColorRect
var said: Label
## How long the jump's taken so far, in the corner (Russell, 25 Dec: to see how long jumps take).
var clock: Label
var _look: ShaderMaterial
var _fade := 0.0
var _fade_to := 0.0
var _lines: Array = []
var _line_left := 0.0
var _started := 0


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
	clock = Style.label("", 18, Style.MUTED)
	clock.name = "Clock"
	clock.autowrap_mode = TextServer.AUTOWRAP_OFF  # (the style wraps; with no width of its own it wrapped a letter a line)
	clock.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 28)
	clock.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(clock)
	visible = false


## Into the tunnel: it fades in, the hum strains, and the ship's lines begin. look: this wormhole's own
## (jump.gd's tunnel_look); {} the plain one.
func start(lines: Array, look := {}) -> void:
	_look.set_shader_parameter("colour", look.get("colour", Style.COOL))
	_look.set_shader_parameter("throat_colour", look.get("throat", Style.COOL.lerp(Color.WHITE, 0.4)))
	_look.set_shader_parameter("speed", float(look.get("speed", 1.6)))
	_look.set_shader_parameter("twist_rate", float(look.get("twist", 0.25)))
	_look.set_shader_parameter("fineness", float(look.get("fineness", 3.0)))
	_look.set_shader_parameter("rings", float(look.get("rings", 0.0)))
	active = true
	visible = true
	_fade_to = 1.0
	_lines = lines.duplicate()
	_line_left = 0.0
	said.text = ""
	_started = Time.get_ticks_msec()
	Game.hum.strain = 1.0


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


func _process(delta: float) -> void:
	if not visible:
		return
	_fade = move_toward(_fade, _fade_to, delta / (FADE_IN if _fade_to > _fade else FADE_OUT))
	_look.set_shader_parameter("fade", _fade)
	var view := get_viewport().get_visible_rect().size
	_look.set_shader_parameter("aspect", Vector2(view.x / maxf(view.y, 1.0), 1.0))
	if _fade_to > 0.0:
		clock.text = "In the wormhole · %d s" % int((Time.get_ticks_msec() - _started) / 1000.0)
	clock.modulate.a = _fade
	_line_left -= delta
	if _line_left <= 0.0:
		said.text = str(_lines.pop_front()) if not _lines.is_empty() else ""
		_line_left = LINE_SECONDS
	said.modulate.a = _fade * clampf(_line_left / 0.5, 0.0, 1.0) * clampf((LINE_SECONDS - _line_left) / 0.4, 0.0, 1.0)
	if _fade <= 0.0 and _fade_to <= 0.0:
		visible = false
		active = false
