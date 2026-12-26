extends Node3D
## In a system: the open game's current system built from code's dice (galaxy.gd), with the ship
## seen from outside (the view moved round it and zoomed: orbit_camera.gd). The star glows and lights
## it all (its surface churning, a glow round it); a rocky planet wears its painted map once it's made, grey
## till then, and a giant its bands (planet_look.gd); the belt is a ring of
## rocks; a station, wreck or other extra is its kind's own small model (extra_look.gd); the wormholes are throats of light that
## bend what's behind them (wormhole.gdshader), never locked. Its names and looks are written while the player flies
## (system_writer.gd), stand-ins showing till each layer comes. The system map (M) and
## the galaxy map (G) are how the ship's sent anywhere: it flies itself, code setting how long the
## trip takes (flight.gd). Esc pauses, with the options. Saved on every arrival, and on leaving.

const Style = preload("res://scripts/ui/style.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const Flight = preload("res://scripts/space/flight.gd")
const GameMenu = preload("res://scripts/ui/game_menu.gd")
const GenericShip = preload("res://scripts/ship/generic_ship.gd")
const ShipLights = preload("res://scripts/ship/ship_lights.gd")
const MadeShip = preload("res://scripts/ship/made_ship.gd")
const Shaper = preload("res://scripts/ai/shaper.gd")
const ParkingOrbit = preload("res://scripts/space/parking_orbit.gd")
const OrbitCamera = preload("res://scripts/space/orbit_camera.gd")
const SpaceBackdrop = preload("res://scripts/space/space_backdrop.gd")
const SystemMap = preload("res://scripts/system/system_map.gd")
const GalaxyMap = preload("res://scripts/system/galaxy_map.gd")
const ShipPanel = preload("res://scripts/system/ship_panel.gd")
const ResonancePanel = preload("res://scripts/system/resonance_panel.gd")
const Resonance = preload("res://scripts/galaxy/resonance.gd")
const LogPanel = preload("res://scripts/system/log_panel.gd")
const SystemTheme = preload("res://scripts/galaxy/theme.gd")
const CaptainsLog = preload("res://scripts/galaxy/captains_log.gd")
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const PlacePanel = preload("res://scripts/system/place_panel.gd")
const SituationPanel = preload("res://scripts/system/situation_panel.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const RunLog = preload("res://scripts/util/run_log.gd")
const Settings = preload("res://scripts/settings.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const PlanetLook = preload("res://scripts/space/planet_look.gd")
const ExtraLook = preload("res://scripts/space/extra_look.gd")
const Jump = preload("res://scripts/galaxy/jump.gd")
const TunnelTake = preload("res://scripts/ship/tunnel_take.gd")
const TravelTake = preload("res://scripts/ship/travel_take.gd")
const TravelEffect = preload("res://scripts/ship/travel_effect.gd")
const SystemWriter = preload("res://scripts/ai/system_writer.gd")
const ChannelPanel = preload("res://scripts/system/channel_panel.gd")
const STAR := preload("res://shaders/star.gdshader")
const STAR_GLOW := preload("res://shaders/star_glow.gdshader")
const WORMHOLE := preload("res://shaders/wormhole.gdshader")

const TURN := 3.0  # how quickly the ship turns to face where it's going
const TOAST_SECONDS := 4.0
const HINT_AFTER_JUMP := 4.0  # seconds after "Through to..." that a new system says its trouble
const SOUR := Color(0.78, 0.48, 0.32)  # a part come back sour, on its string
const CHANNEL_GAP := 10.0  # between the ship's channel and the status box above it, the view buttons below
const TOAST_ABOVE := 64  # how far the toast's box sits off the foot of the screen (over the button row)
const TOAST_WIDTH := 720.0  # the widest the toast's box gets before it wraps
const READING := 15.0  # letters a second a toast stays up for, past its first few seconds

var game := {}  # the open game this was built for (Game.current when it opened)
var system := {}
var ship: Node3D
var camera: OrbitCamera
var menu: GameMenu
var system_map: SystemMap
var galaxy_map: GalaxyMap
var ship_panel: ShipPanel
var resonance_panel: ResonancePanel
var log_panel: LogPanel
var resonance_button: Button  # shown while the system owes the ship a resonance
var place_panel: PlacePanel
var situation_panel: SituationPanel
var deal_button: Button  # shown while the ship's at a place the trouble sent it to
var trouble_line: Label  # where the trouble sends the ship, under the strings (its words on hover)
var music_note: Label  # beside the strings: "being composed" till the theme's made
var making_line: Label  # under it all: what of this system is still to be made (hidden once it all is)
var strings := {}  # the theme's three strings on the status panel, by part: lit when it's heard
var trip: Flight
## The ship's own way of travelling, drawn on it (null: none picked, it flies as every ship does).
var travel: TravelEffect
var status: Label
var view_buttons := {}  # each camera view's button, by view (orbit_camera.gd's VIEWS)
var hud: Array[Control] = []  # the status panel and the buttons: hidden under an open map, whose title sits there
var toast: Label
var channel: ChannelPanel  # the ship and crew talking, between the status box and the view buttons
## The toast's box: above the buttons, growing upwards, never over them (Russell, 25 Dec: the words were all over the UI).
var toast_box: PanelContainer
var title: Label  # the system's name, on the status panel
var labels := {}  # each place's name over it in space, by id
var jump_button: Button  # shown while the ship's at a wormhole
var jumping := false
var _channel_under: Control  # the status box the channel sits under, and the view buttons it sits over
var _channel_over: Control
var _bob := 0.0
var _orbit_angle := 0.0  # how far round the place it's at the ship has circled (parking_orbit.gd)
var _toast_left := 0.0
var _said_under := ""  # what was said while the situation panel covered it


func _ready() -> void:
	if Game.current.is_empty():  # (the scene run on its own, from the editor: a game that's never saved)
		var galaxy := Galaxy.make(1)
		Game.current = SaveStore.new_game({"name": "A test ship"}, galaxy, Galaxy.start(galaxy))
		Game.current["demo"] = true
	game = Game.current
	system = Game.system()
	_build_space()
	Game.hum.use_ship(game.get("ship", {}))  # (its own hum once made; the generic one till then)
	ship = make_ship(game.get("ship", {}))
	travel = TravelEffect.on(ship, TravelTake.of(game.get("ship", {})), MadeShip.LENGTH) as TravelEffect
	add_child(ship)
	add_child(ShipLights.new(ship, ShipLights.FLIGHT))  # (beside the star's light, on the ship alone)
	ship.position = parked_at(str(game["where"]["at"]))
	_join_orbit()
	ship.look_at(ship.position + ParkingOrbit.heading(_orbit_angle), Vector3.UP)
	camera = OrbitCamera.new()
	camera.target = ship
	add_child(camera)
	camera.set_view(str(Settings.value("view", "camera")))  # (the view last picked)
	_build_ui()
	_say_where()
	Game.chatter.board(game)
	Game.system_writer.worded.connect(_on_worded)
	Game.system_writer.painted.connect(_on_painted)
	Game.system_writer.composed.connect(_on_composed)
	Game.system_writer.logged.connect(func(_jump: int) -> void: log_panel.reword(game))
	if not Game.theme_player.play(system):  # (its music, if it's made: the parts that are back)
		Game.theme_player.stop()
	Game.system_writer.hummed.connect(func() -> void:
		Game.hum.use_ship(game.get("ship", {}))
		var settled := "Your ship's engines settle into a hum of their own."
		say(settled if _toast_left <= 0.0 else "%s\n%s" % [toast.text, settled]))  # (never over what's still being said)
	Game.system_writer.write(game, system)  # (its words, if it lacks any, and the ship's own hum: made while the player flies)
	if Game.tunnel.active:  # (come out of a jump: the tunnel fades now the system's here)
		Game.tunnel.finish()
		Game.chatter.happened("The ship has come out of the wormhole into a new system, %s." % system["name"])
		_say_later.call_deferred("Through to %s." % system["name"])
		get_tree().create_timer(HINT_AFTER_JUMP).timeout.connect(_hint_if_here)
	else:
		_hint_first.call_deferred()  # (an opened journey whose words are already written)
	for arg in OS.get_cmdline_user_args():  # (-- --open=system_map: opened at once, for pictures: tools/take_shots.sh)
		if arg == "--open=system_map":
			_show_map.call_deferred(system_map, true)
		elif arg == "--open=galaxy_map":
			_show_map.call_deferred(galaxy_map, true)
	RunLog.write("system", {"id": system["id"], "name": system["name"], "at": game["where"]["at"]})


## Leaving the system: its words stop till it's opened again (the next open carries on from the layer cut short).
func _exit_tree() -> void:
	if travel != null and trip != null:
		Game.hum.strain = 0.0  # (left mid-trip: its travelling hum's let go)
	if not jumping:
		Game.chatter.leave()  # (back to the title: the channel goes quiet; through a jump it carries on)
	if Game.system_writer.system_id == str(system.get("id", "")):
		Game.system_writer.stop()


## The ship as the yard made it: its whole model if it's done; while it's still being made, a pale outline
## (or an older journey's rough shape) till it's swapped in; else the default ship (built from its blocks,
## if saved with them).
func make_ship(from: Dictionary) -> Node3D:
	var made: Dictionary = from.get("model", {})
	var whole := str(made.get("whole", ""))
	var file := whole if whole != "" else str(made.get("rough", ""))
	if file != "" or str(made.get("picture", "")) != "":
		var model := MadeShip.new(file, str(made.get("look", "painted")), str(made.get("moves", MadeShip.ShipMoves.PLAIN)))
		if file == "" or model.path == file:
			if whole == "":
				var making := Game.ship_works.busy() and Game.ship_works.for_game == str(game.get("id", ""))
				var why_not := "" if making else Game.ship_works.resume_whole(game)  # (lost to a quit or a new ship: made again)
				if why_not == "":
					Game.ship_works.shaped.connect(_on_whole_made)
					Game.ship_works.failed.connect(_on_whole_failed)
				else:
					_say_later.call_deferred("Your ship flies %s for now: its whole shape can't be made yet (%s)." % [_flies(model), why_not])
			return model
		model.free()
	return GenericShip.new(from.get("blocks", {}))


## What a ship still waiting for its whole shape flies as.
static func _flies(model: Node3D) -> String:
	return "as an outline" if model is MadeShip and (model as MadeShip).path == "" else "its rough shape"


## The whole model, done in flight (kept and saved by the ship works), takes the outline's place.
func _on_whole_made(stage: String, path: String) -> void:
	if stage != Shaper.WHOLE or not (ship is MadeShip):
		return
	(ship as MadeShip).swap(path)
	say("Your ship is whole now.")
	RunLog.write("whole_in_flight", {"path": path})


func _on_whole_failed(stage: String, error: String) -> void:
	if stage == Shaper.WHOLE:
		say("Your ship's whole shape couldn't be made (%s): it flies %s." % [error, _flies(ship)])


func _say_later(words: String) -> void:
	if toast != null:
		say(words)


## Where the ship waits by a place: on its sunward side, clear of it by its size.
func parked_at(id: String) -> Vector3:
	var p := Galaxy.place(system, id)
	if p.is_empty():
		p = Galaxy.place(system, "star")
	var at: Vector3 = p["position"]
	var outward := at.normalized() if at.length() > 0.001 else Vector3.BACK
	var gap := float(p["radius"]) * 2.5 + 4.0
	return at + outward * gap if p["kind"] == "star" else at - outward * gap


## Sends the ship to a place; it flies itself, the time set by code.
func fly_to(id: String) -> void:
	var p := Galaxy.place(system, id)
	if p.is_empty():
		return
	if trip == null and str(game["where"]["at"]) == id:
		say("You're at %s already." % p["name"])
		return
	trip = Flight.plan(ship.position, p["position"], float(p["radius"]), float(system["star"]["radius"]), id)
	if travel != null:
		travel.end()  # (setting off, in its own way)
	game["where"]["at"] = id  # (quitting on the way arrives there next time)
	RunLog.write("fly", {"to": id, "seconds": snappedf(trip.seconds, 0.1)})
	_say_where()


func _process(delta: float) -> void:
	_bob += delta
	if trip != null:
		var arrived := trip.advance(delta)
		ship.position = trip.where()
		var facing := ship.global_transform.looking_at(ship.position + trip.heading(), Vector3.UP).basis
		ship.basis = ship.basis.slerp(facing, clampf(TURN * delta, 0.0, 1.0)).orthonormalized()
		ship.set_thrust(trip.thrust())
		Game.hum.thrust = trip.thrust()
		if travel != null:  # (its own way of travelling: travel_take.gd)
			travel.going = clampf(minf(trip.elapsed, trip.seconds - trip.elapsed) * 2.0, 0.0, 1.0)
			Game.hum.strain = TravelTake.strain(travel.take, trip.elapsed)
		if arrived:
			_arrive()
		elif int(_bob * 4.0) % 2 == 0:
			_say_where()
	else:
		_circle(delta)
	if _toast_left > 0.0:
		_toast_left -= delta
		toast_box.modulate.a = clampf(_toast_left, 0.0, 1.0)


## What of this system is still to be made, in plain words ("its words", "its music", "2 maps", "5 pictures"): [] once
## it all is. So what's built and what's building is plain to see (Russell, 25 Dec 2026).
func still_to_make() -> Array:
	var left := []
	if not SystemWords.left(system).is_empty():
		left.append("its words")
	if Game.system_writer.uncomposed(game, system):
		left.append("its music")
	var maps: int = SystemWriter.unpainted(system).size()
	if not SystemWords.written(system):  # (their surfaces aren't written yet: every rocky world's map is still to come)
		maps = system["planets"].filter(func(b: Dictionary) -> bool: return not SystemWords.giant(b)).size()
	if maps > 0:
		left.append("%d map%s" % [maps, "" if maps == 1 else "s"])
	var pictures: int = SystemWriter.unpictured(system).size() if SystemWords.written(system) else SystemWords.pictured(system).size()
	if pictures > 0:
		left.append("%d picture%s" % [pictures, "" if pictures == 1 else "s"])
	return left


## The three strings lit by each part's state: heard (back), sour, or still lost; each says where it's held. Under
## them, where the trouble still sends the ship, or that it's put right.
func _show_strings() -> void:
	if making_line != null:
		var left := still_to_make()
		making_line.text = "Still being made: %s." % ", ".join(left)
		making_line.visible = not left.is_empty()
		music_note.text = "being composed" if left.has("its music") else ("not made" if not SystemTheme.made(system) else "")
	if trouble_line != null:
		var still: Array = Trouble.places(system).filter(func(id: String) -> bool: return Trouble.open_at(system, id)).map(
			func(id: String) -> String: return str(Galaxy.place(system, id).get("name", id)))
		trouble_line.text = "Put right: all its music is back." if Trouble.solved(system) else "Something's wrong at %s." % " and ".join(still)
		trouble_line.add_theme_color_override("font_color", Style.ACCENT if Trouble.solved(system) else SOUR)
		var said := SystemWords.look(system, "trouble")
		Style.tip(trouble_line, said if said != "" else "What's wrong is still being written.", "The trouble")
	for part in system.get("trouble", {}).get("parts", []):
		var line: ColorRect = strings.get(str(part["part"]))
		if line == null:
			continue
		var state := str(part["state"])
		line.color = Style.ACCENT if state == "back" else (SOUR if state == "sour" else Color(Style.MUTED, 0.3))
		var which := str(Trouble.PART_NAMES[str(part["part"])])
		var where := str(Galaxy.place(system, str(part["at"])).get("name", "")) if str(part["at"]) != "" else ""
		var said := "lost: held at %s" % where
		if where == "":
			said = "heard since you arrived"
		elif state != "lost":
			said = "back from %s%s" % [where, ", but sour" if state == "sour" else ""]
		Style.tip(line, "%s: %s." % [which.left(1).to_upper() + which.substr(1), said], "The music")


## The trouble's hint, if this view's still open (a timer's call after a jump).
func _hint_if_here() -> void:
	if is_inside_tree():
		_hint_first()


## Each system's trouble, said once (when its words are written): what's wrong and where the rest of its music is
## held; the first time in a journey, the keys too.
func _hint_first() -> void:
	if bool(system.get("hinted", false)) or SystemWords.look(system, "trouble") == "" or Trouble.solved(system):
		return
	system["hinted"] = true
	var names: Array = Trouble.places(system).filter(func(id: String) -> bool: return Trouble.open_at(system, id)).map(
		func(id: String) -> String: return str(Galaxy.place(system, id).get("name", id)))
	var keys := "" if bool(game.get("hinted", false)) else ": fly there (System map, M) and deal with it (T)"
	game["hinted"] = true
	say("%s Only part of its music is heard; the rest is held at %s%s." % [SystemWords.look(system, "trouble"), " and ".join(names), keys])
	Game.save()


## Opens (or closes) the trouble at the place the ship's at, if the trouble sent it there and it's not flying.
func deal() -> void:
	if situation_panel.visible:
		_show_map(null, false)
	elif trip == null and not jumping and not Trouble.part_at(system, str(game["where"]["at"])).is_empty():
		_show_map(situation_panel, true)


## A try was kept: the status and the strings shown again; the system put right said once.
func _on_part_changed(part: Dictionary) -> void:
	Game.theme_player.play(system)  # (a part back swells in; a sour one out of tune)
	Game.chatter.happened(_fact_of(part))
	if Trouble.solved(system):
		var found := Galaxy.find_way(system, int(game["galaxy"].get("seed", 0)))  # (the tune whole: a way on, once)
		var put_right := "All of %s's music is back: the system's put right." % system["name"]
		if not found.is_empty():
			_add_wormhole(found)
			Game.save()
			RunLog.write("way_found", {"system": system["id"], "wormhole": found["id"]})
			Game.system_writer.write(game, system)  # (its Here picture)
			put_right += " The whole tune rings a new wormhole open: %s, on the system map (M)." % found["name"]
		say(put_right)
		if situation_panel.visible:
			_said_under = put_right  # (said again when the panel's closed: it covers the words)
	_say_where()


## A try at a part of the trouble, as a fact for the channel: what the captain tried, how code's dice had it go,
## and where that leaves the part and the system.
func _fact_of(part: Dictionary) -> String:
	var tries: Array = part.get("tries", [])
	if tries.is_empty():
		return ""
	var last: Dictionary = tries[-1]
	var place := str(Galaxy.place(system, str(part.get("at", ""))).get("name", "a place here"))
	var whose := " %s's idea" % last["by_name"] if str(last.get("by_name", "")) != "" else ""  # (so a crew member crediting themselves is right)
	var fact := "At %s the captain tried%s: \"%s\". How it went: %s." % [place, whose, str(last.get("attempt", "")).left(160), str(last.get("outcome", ""))]
	if str(part.get("state", "")) == "back":
		fact += " That part of %s's music is back." % system["name"]
	elif str(part.get("state", "")) == "sour":
		fact += " That part of the music came back sour, out of tune."
	if Trouble.solved(system):
		fact += " All of the system's music is back now: it's put right."
	return fact


## What was said while the Deal with it screen covered it (the system put right, its new wormhole), said again.
func _say_what_was_missed() -> void:
	if Resonance.owed(system) and _said_under != "":
		_show_map(resonance_panel, true)  # (just put right: its resonance picked first, then what was missed)
	elif _said_under != "":
		say(_said_under)
		_said_under = ""


## The resonance page, opened (R, or its button) while the system owes one.
func choose_resonance() -> void:
	if resonance_panel.visible:
		_resonance_done("")
	elif trip == null and not jumping and Resonance.owed(system):
		_show_map(resonance_panel, true)


## The resonance page closed: picked, left behind, or put off (said ""); saved, and said with what was missed under it.
func _resonance_done(said: String) -> void:
	if said != "":
		Game.save()
		RunLog.write("resonance", {"system": system["id"], "picked": system.get("resonance", -1), "said": said})
		Game.chatter.happened("The captain has chosen what this system leaves in the ship. %s" % said)
	_show_map(null, false)
	var both := [said, _said_under].filter(func(line: String) -> bool: return line != "")
	_said_under = ""
	if not both.is_empty():
		say("\n".join(both))
	_say_where()


## The place the ship's at, or the star.
func _here() -> Dictionary:
	var p := Galaxy.place(system, str(game["where"]["at"]))
	return p if not p.is_empty() else Galaxy.place(system, "star")


func _join_orbit() -> void:
	_orbit_angle = ParkingOrbit.angle_of(_here()["position"], ship.position)


## Not flying: circling the place it's at, turning smoothly from the way it came in.
func _circle(delta: float) -> void:
	var p := _here()
	var radius := ParkingOrbit.radius_for(float(p["radius"]))
	_orbit_angle = wrapf(_orbit_angle + ParkingOrbit.turned(radius, delta), -PI, PI)
	var bob := 0.0 if ship is MadeShip else sin(_bob * 0.8) * 0.08  # (a made ship hovers in its own way: ship_moves.gd)
	ship.position = ParkingOrbit.point(p["position"], radius, _orbit_angle) + Vector3.UP * bob
	var facing := ship.global_transform.looking_at(ship.position + ParkingOrbit.heading(_orbit_angle), Vector3.UP).basis
	ship.basis = ship.basis.slerp(facing, clampf(TURN * delta, 0.0, 1.0)).orthonormalized()


func _arrive() -> void:
	var p := Galaxy.place(system, trip.destination)
	trip = null
	_join_orbit()
	ship.set_thrust(0.0)
	Game.hum.thrust = 0.0
	if travel != null:
		travel.going = 0.0
		travel.end()  # (arriving, in its own way)
		Game.hum.strain = 0.0
	Game.save()
	RunLog.write("arrived", {"at": p["id"]})
	if p["kind"] == "wormhole":
		var to := Galaxy.leads_to(game["galaxy"], system, str(p["id"]))
		say("%s is open%s. Jump through: J." % [p["name"], ", to %s" % to if to != "" else ", to somewhere not yet seen"])
	elif Trouble.open_at(system, str(p["id"])):
		say("Arrived at %s. Something's wrong here: deal with it, T." % p["name"])
	else:
		var seen := SystemWords.look(system, str(p["id"]))
		say("Arrived at %s.%s" % [p["name"], "" if seen == "" else " " + first_sentence(seen)])
	_say_where()


func _unhandled_input(event: InputEvent) -> void:
	if menu.is_open():
		return
	if event.is_action_pressed("system_map"):
		_show_map(system_map, not system_map.visible)
	elif event.is_action_pressed("galaxy_map"):
		_show_map(galaxy_map, not galaxy_map.visible)
	elif event.is_action_pressed("ship_panel"):
		_show_map(ship_panel, not ship_panel.visible)
	elif event.is_action_pressed("jump"):
		jump()
	elif event.is_action_pressed("place_panel"):
		_show_map(place_panel, not place_panel.visible)
	elif event.is_action_pressed("situation"):
		deal()
	elif event.is_action_pressed("resonance"):
		choose_resonance()
	elif event.is_action_pressed("log"):
		_show_map(log_panel, not log_panel.visible)
	elif event.is_action_pressed("camera_view"):
		camera.next_view()
	elif event.is_action_pressed("ui_cancel"):
		if resonance_panel.visible:
			_resonance_done("")  # (put off: still owed)
		elif _covered():
			_show_map(null, false)
		else:
			menu.open()
	else:
		return
	get_viewport().set_input_as_handled()


## The camera's view changed (a button, C, or the player taking it back to Free): its button lit, and
## remembered for next time.
func _on_view_changed(now: String) -> void:
	for v in view_buttons:  # (each set: lit without its signal, the group doesn't unlight the others)
		view_buttons[v].set_pressed_no_signal(v == now)
	if str(Settings.value("view", "camera")) != now:
		Settings.change("view", "camera", now)


## A look's first sentence, and where the rest is if there's more (Here, P).
static func first_sentence(words: String) -> String:
	var end := words.find(". ")
	return words if end < 0 else words.left(end + 1) + " (More: Here, P.)"


## A short message at the foot of the screen, in its box, that fades.
func say(words: String) -> void:
	toast.text = words
	_toast_left = TOAST_SECONDS + maxf(words.length() - 40, 0) / READING
	var wide := toast.get_theme_font("font").get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, toast.get_theme_font_size("font_size")).x
	toast.custom_minimum_size.x = minf(wide + 2.0, TOAST_WIDTH)  # (a short one in a small box; a long one wrapped)
	toast_box.modulate.a = 1.0


func _show_map(which: Control, on: bool) -> void:
	var was_dealing := situation_panel.visible
	var was_reading := log_panel.visible
	system_map.visible = which == system_map and on
	galaxy_map.visible = which == galaxy_map and on
	ship_panel.visible = which == ship_panel and on
	place_panel.visible = which == place_panel and on
	situation_panel.visible = which == situation_panel and on
	resonance_panel.visible = which == resonance_panel and on
	log_panel.visible = which == log_panel and on
	if log_panel.visible:
		log_panel.show_log(game)
	elif was_reading and not jumping and not Game.theme_player.play(system):
		Game.theme_player.stop()  # (an entry's music was playing: back to this system's, or none)
	if resonance_panel.visible:
		resonance_panel.show_offers(game, system)
	for part in hud:
		part.visible = not _covered()
	if place_panel.visible:
		place_panel.show_place(system, str(game["where"]["at"]) if trip == null else trip.destination, game["galaxy"])
	if situation_panel.visible:
		situation_panel.show_situation(game, system, str(game["where"]["at"]))
	if ship_panel.visible:
		ship_panel.show_ship(game.get("ship", {}))
	if system_map.visible:
		system_map.destination = trip.destination if trip != null else ""
		system_map.show_system(system, game["galaxy"])
	if galaxy_map.visible:
		galaxy_map.show_galaxy(game["galaxy"], str(system["id"]))
	if was_dealing and not _covered():
		_say_what_was_missed()  # (however it was closed: Back, Esc or T)


## Through the wormhole the ship's at (never locked: concept, "The jump, first build"): the next system made
## by code if it's new, the tunnel up while its words are written, and the system opened when they're done
## (or at the tunnel's most time, whatever's made). Saved as it goes, so a quit mid-jump comes out there.
func jump() -> void:
	var hole := _here()
	if jumping or trip != null or str(hole.get("kind", "")) != "wormhole" or _covered():  # (never under an open page)
		return
	jumping = true
	var from := str(system["id"])
	var to := Jump.through(game["galaxy"], system, str(hole["id"]))
	var next: Dictionary = game["galaxy"]["systems"][to]
	var its := Jump.tunnel_look(game["galaxy"], system, next)
	Game.tunnel.start(Jump.lines(system), TunnelTake.applied(its, game.get("ship", {})))  # (this wormhole's own roll, as this ship takes it)
	Game.chatter.fill()  # (everyday talk made ahead, for the trip: the card's busy with the next system)
	Game.theme_player.stop()  # (this system's music left behind)
	game["where"] = {"system": to, "at": Jump.way_back(next, from)}
	game["jumps"] = int(game.get("jumps", 0)) + 1
	var entry := CaptainsLog.enter(game, system)  # (the stay's facts, code's; worded behind the next system's words)
	RunLog.write("log_entry", {"jump": entry["jump"], "system": from, "facts": entry["facts"]})
	Game.save()
	RunLog.write("jump", {"from": from, "to": to, "through": hole["id"]})
	Game.system_writer.write(game, next)  # (its words, first: what the tunnel waits for)
	var seconds: float = await Game.tunnel.through(func() -> bool: return SystemWords.written(next))
	RunLog.write("jumped", {"to": to, "seconds": snappedf(seconds, 0.1), "written": SystemWords.written(next), "left": SystemWords.left(next)})
	Game.to_system()


## The ship's channel fitted between the status box and the view buttons, whatever size they and the window are.
func _fit_channel() -> void:
	if not is_instance_valid(_channel_under) or not is_instance_valid(_channel_over):
		return
	channel.position = Vector2(_channel_under.position.x, _channel_under.position.y + _channel_under.size.y + CHANNEL_GAP)
	channel.size = Vector2(maxf(_channel_under.size.x, ChannelPanel.WIDTH), maxf(_channel_over.position.y - CHANNEL_GAP - channel.position.y, 0.0))


## Whether a map or a page is open over the system.
func _covered() -> bool:
	var pages: Array[Control] = [system_map, galaxy_map, ship_panel, place_panel, situation_panel, resonance_panel, log_panel]
	return pages.any(func(page: Control) -> bool: return page.visible)


func _on_place_picked(id: String) -> void:
	_show_map(null, false)
	fly_to(id)


func _on_system_picked(id: String) -> void:
	if id == str(system["id"]):
		say("You're in %s." % system["name"])
	else:
		say("Autopilot to other systems comes with jumping.")


func _say_where() -> void:
	var star: Dictionary = system["star"]
	var kind := "A class %s star" % star["class"]
	if not system.get("companion", {}).is_empty():
		kind += ", with a class %s companion" % system["companion"]["class"]
	var doing := ""
	if trip != null:
		doing = "Flying to %s · %d s" % [Galaxy.place(system, trip.destination)["name"], trip.seconds_left()]
	else:
		doing = "At %s" % Galaxy.place(system, str(game["where"]["at"])).get("name", "?")
	status.text = "%s\n%s" % [kind, doing]
	if jump_button != null:
		jump_button.visible = trip == null and not jumping and str(_here().get("kind", "")) == "wormhole"
	_show_strings()
	if resonance_button != null:
		resonance_button.visible = trip == null and not jumping and Resonance.owed(system)
	if deal_button != null:
		var part := Trouble.part_at(system, str(game["where"]["at"]))
		deal_button.visible = trip == null and not jumping and not part.is_empty()
		deal_button.text = "Deal with it  (T)" if str(part.get("state", "")) == "lost" else "What happened  (T)"
	var seen := [SystemWords.look(system, "star"), SystemWords.look(system, "sky")].filter(func(w: String) -> bool: return w != "")
	Style.tip(status, "\n\n".join(seen + [Galaxy.star_notes(system)]), "Class %s star" % star["class"])


## This system's theme was made: it plays from now, the parts that are back.
func _on_composed(system_id: String) -> void:
	_show_strings.call_deferred()  # (its music's made: no longer "being composed")
	if system_id == str(system["id"]) and Game.theme_player.play(system) and not jumping:
		var heard := "The hull picks up this system's music: %d of its %d parts." % [Trouble.back(system), Trouble.PARTS.size()]
		say(heard if _toast_left <= 0.0 else "%s\n%s" % [toast.text, heard])  # (never over what's still being said: the trouble's hint)


## A layer of this system's words came: its names shown again (the looks are read as they're needed).
func _on_worded(system_id: String, layer: String) -> void:
	if system_id != str(system["id"]):
		return
	if layer == "maps":
		for body in system["planets"]:
			if SystemWords.giant(body):
				_dress(body)
	title.text = str(system["name"])
	for p in Galaxy.places(system):
		if labels.has(p["id"]):
			labels[p["id"]].text = Galaxy.shown_name(game["galaxy"], system, p)
	_say_where()
	if layer == "trouble":
		_hint_first()
		if situation_panel.visible and not situation_panel.busy():
			_show_map(situation_panel, true)  # (its title and what's wrong, now written)
	if place_panel.visible:
		_show_map(place_panel, true)  # (filled again with what's just come)


func _build_space() -> void:
	var sky: Dictionary = system.get("sky", {})
	SpaceBackdrop.add(self, Galaxy.band_for(game["galaxy"], system), float(sky.get("stars", 0.6)), float(sky.get("seed", 0.0)))
	var star: Dictionary = system["star"]
	_add_star(star, Vector3.ZERO, "Star")
	var companion: Dictionary = system.get("companion", {})
	if not companion.is_empty():
		var off := Vector3(cos(float(companion["angle"])), 0, sin(float(companion["angle"]))) * float(companion["distance"])
		_add_star(companion, off, "Companion")
	for body in system["planets"]:
		var mesh := SphereMesh.new()
		mesh.radius = float(body["radius"])
		mesh.height = float(body["radius"]) * 2.0
		mesh.radial_segments = 64
		mesh.rings = 32
		var planet := MeshInstance3D.new()
		planet.name = str(body["id"])
		planet.mesh = mesh
		planet.position = Galaxy.position(body)
		add_child(planet)
		_dress(body)
		var ring := PlanetLook.rings(system, body)
		if ring != null:
			planet.add_child(ring)
		_add_label(str(body["id"]), str(body["name"]), planet.position + Vector3(0, float(body["radius"]) + 2.0, 0))
	for extra in system.get("extras", []):
		_add_extra(extra)
	if not system.get("belt", {}).is_empty():
		_add_belt(system["belt"])
	for hole in system["wormholes"]:
		_add_wormhole(hole)


## A wormhole in space: a throat of light that bends what's behind it, and its label.
func _add_wormhole(hole: Dictionary) -> void:
	var square := QuadMesh.new()
	square.size = Vector2.ONE * float(hole["radius"]) * 2.0 / 0.42  # (its throat the ring's old size)
	var look := ShaderMaterial.new()
	look.shader = WORMHOLE
	look.set_shader_parameter("colour", Style.RESONANT if bool(hole.get("found", false)) else Style.COOL)  # (rung open: its own colour)
	var to := str(hole.get("to", ""))
	if to != "" and game["galaxy"]["systems"].has(to):  # (taken: the star beyond glimpsed down its throat)
		look.set_shader_parameter("beyond", Galaxy.colour(str(game["galaxy"]["systems"][to]["star"]["colour"])))
	look.set_shader_parameter("seed", float(absi(hash(str(system["id"]) + str(hole["id"]))) % 100))
	var wormhole := MeshInstance3D.new()
	wormhole.name = str(hole["id"])
	wormhole.mesh = square
	wormhole.material_override = look
	wormhole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wormhole.position = Galaxy.position(hole)
	add_child(wormhole)
	var over := wormhole.position + Vector3(0, float(hole["radius"]) * 1.9 + 1.0, 0)  # (over its glow)
	_add_label(str(hole["id"]), Galaxy.shown_name(game["galaxy"], system, hole), over)


func _add_star(star: Dictionary, at: Vector3, called: String) -> void:
	var colour := Galaxy.colour(str(star["colour"]))
	var mesh := SphereMesh.new()
	mesh.radius = float(star["radius"])
	mesh.height = float(star["radius"]) * 2.0
	mesh.radial_segments = 64
	mesh.rings = 32
	var look := ShaderMaterial.new()
	look.shader = STAR
	look.set_shader_parameter("colour", colour)
	look.set_shader_parameter("seed", float(absi(hash(str(system["id"]) + called)) % 1000))
	var sun := MeshInstance3D.new()
	sun.name = called
	sun.mesh = mesh
	sun.material_override = look
	sun.position = at
	add_child(sun)
	var square := QuadMesh.new()
	square.size = Vector2.ONE * float(star["radius"]) * 6.0
	var halo := ShaderMaterial.new()
	halo.shader = STAR_GLOW
	halo.set_shader_parameter("colour", colour)
	halo.set_shader_parameter("star", 1.0 / 3.0)
	var glow := MeshInstance3D.new()
	glow.name = called + "Glow"
	glow.mesh = square
	glow.material_override = halo
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow.position = at
	add_child(glow)
	var light := OmniLight3D.new()
	light.light_color = colour
	light.light_energy = 2.5 if called == "Star" else 1.2
	light.omni_range = 4000.0
	light.omni_attenuation = 0.4
	light.position = at
	add_child(light)


func _add_belt(belt: Dictionary) -> void:
	var rock := SphereMesh.new()
	rock.radius = 0.6
	rock.height = 1.0
	rock.radial_segments = 6
	rock.rings = 3
	var look := StandardMaterial3D.new()
	look.albedo_color = Color(0.45, 0.42, 0.4)
	look.roughness = 1.0
	rock.material = look
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = rock
	many.instance_count = int(belt["rocks"])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(system["id"]) + "/belt rocks")
	for i in many.instance_count:
		var angle := rng.randf() * TAU
		var r := float(belt["orbit"]) + rng.randf_range(-1.0, 1.0) * float(belt["width"]) / 2.0
		var turned := Basis.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, 0)).scaled(Vector3.ONE * rng.randf_range(0.5, 2.2))
		many.set_instance_transform(i, Transform3D(turned, Vector3(cos(angle) * r, rng.randf_range(-1.5, 1.5), sin(angle) * r)))
	var belt_node := MultiMeshInstance3D.new()
	belt_node.name = "Belt"
	belt_node.multimesh = many
	add_child(belt_node)


## A planet's look put on (again): its painted map, or its bands, as far as they're made.
func _dress(body: Dictionary) -> void:
	var planet := get_node_or_null(str(body["id"])) as MeshInstance3D
	if planet != null:
		planet.material_override = PlanetLook.material(system, body, str(system.get("maps", {}).get(str(body["id"]), "")))
		var ring := planet.get_node_or_null("Rings") as MeshInstance3D
		var fresh := PlanetLook.rings(system, body)
		if ring != null and fresh != null:
			ring.material_override = fresh.material_override
			fresh.free()


## A planet's map was painted: it's put on.
func _on_painted(system_id: String, planet_id: String) -> void:
	if system_id == str(system["id"]):
		for body in system["planets"]:
			if str(body["id"]) == planet_id:
				_dress(body)
		if place_panel.visible:
			_show_map(place_panel, true)
		_show_strings()  # (one fewer still to make)


## An extra (a station, wreck, beacon...), till it's made from its picture: its kind's own small model (extra_look.gd).
func _add_extra(extra: Dictionary) -> void:
	var model := ExtraLook.build(system, extra)
	model.position = Galaxy.position(extra)
	add_child(model)
	_add_label(str(extra["id"]), str(extra["name"]), model.position + Vector3(0, ExtraLook.reach(extra) + 1.0, 0))


func _add_label(id: String, words: String, at: Vector3) -> void:
	var label := Label3D.new()
	label.name = "Label_" + id
	labels[id] = label
	label.text = words
	label.position = at
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.fixed_size = true
	label.pixel_size = 0.0012
	label.font = Style.BODY_FONT
	label.font_size = 28
	label.no_depth_test = true
	label.modulate = Color(Style.MUTED, 0.85)
	label.outline_size = 6
	add_child(label)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var top := Style.panel(14)
	top.name = "Status"
	top.position = Vector2(28, 24)
	layer.add_child(top)
	hud.append(top)
	var col := VBoxContainer.new()
	top.add_child(col)
	title = Style.label(str(system["name"]), 28, Style.ACCENT)
	col.add_child(title)
	status = Style.label("", 16)
	status.custom_minimum_size = Vector2(360, 0)
	col.add_child(status)
	var music := HBoxContainer.new()  # (the theme's three strings: lit as each part's heard; seen as well as heard)
	music.name = "Strings"
	music.add_theme_constant_override("separation", 8)
	col.add_child(music)
	var called := Style.label("Music", 14, Style.MUTED)
	called.autowrap_mode = TextServer.AUTOWRAP_OFF
	music.add_child(called)
	for part: String in Trouble.PARTS:
		var line := ColorRect.new()
		line.name = "String_" + part
		line.custom_minimum_size = Vector2(56, 4)
		line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		music.add_child(line)
		strings[part] = line
	music_note = Style.label("", 13, Style.MUTED)
	music_note.name = "MusicNote"
	music_note.autowrap_mode = TextServer.AUTOWRAP_OFF
	music.add_child(music_note)
	trouble_line = Style.label("", 15, SOUR)  # (where the trouble sends the ship, all the time; its words on hover)
	trouble_line.name = "TroubleLine"
	trouble_line.custom_minimum_size = Vector2(360, 0)
	col.add_child(trouble_line)
	making_line = Style.label("", 13, Style.MUTED)
	making_line.name = "MakingLine"
	making_line.custom_minimum_size = Vector2(360, 0)
	making_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Style.tip(making_line, "What of this system isn't made yet. The badge at the top says which is being made right now, and for how long.", "Still being made")
	col.add_child(making_line)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	buttons.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	buttons.grow_vertical = Control.GROW_DIRECTION_BEGIN
	layer.add_child(buttons)
	hud.append(buttons)
	jump_button = Style.button("Jump  (J)", 17)
	jump_button.name = "Jump"
	jump_button.focus_mode = Control.FOCUS_NONE
	jump_button.pressed.connect(jump)
	jump_button.visible = false
	buttons.add_child(jump_button)
	deal_button = Style.button("Deal with it  (T)", 17)
	deal_button.name = "Deal"
	deal_button.focus_mode = Control.FOCUS_NONE
	deal_button.pressed.connect(deal)
	deal_button.visible = false
	buttons.add_child(deal_button)
	resonance_button = Style.button("A resonance  (R)", 17)
	resonance_button.name = "Resonance"
	resonance_button.focus_mode = Control.FOCUS_NONE
	resonance_button.pressed.connect(choose_resonance)
	resonance_button.visible = false
	Style.tip(resonance_button, "This system's put right: pick what it leaves ringing in your ship, one of three.", "A resonance")
	buttons.add_child(resonance_button)
	for b in [["Here  (P)", func() -> void: _show_map(place_panel, not place_panel.visible)],
			["Ship  (S)", func() -> void: _show_map(ship_panel, not ship_panel.visible)],
			["Log  (L)", func() -> void: _show_map(log_panel, not log_panel.visible)],
			["System map  (M)", func() -> void: _show_map(system_map, not system_map.visible)],
			["Galaxy map  (G)", func() -> void: _show_map(galaxy_map, not galaxy_map.visible)],
			["Menu  (Esc)", func() -> void: menu.open()]]:
		var button := Style.button(b[0], 17)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(b[1])
		buttons.add_child(button)
	buttons.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 24)

	var views := HBoxContainer.new()
	views.name = "Views"
	views.add_theme_constant_override("separation", 6)
	views.grow_vertical = Control.GROW_DIRECTION_BEGIN
	layer.add_child(views)
	hud.append(views)
	var said := Style.label("View  (C)", 15, Style.MUTED)
	said.autowrap_mode = TextServer.AUTOWRAP_OFF
	views.add_child(said)
	var group := ButtonGroup.new()
	for v: String in OrbitCamera.VIEWS:
		var button := Style.button(OrbitCamera.VIEW_NAMES[v], 15)
		button.name = "View_" + v
		button.toggle_mode = true
		button.button_group = group
		button.focus_mode = Control.FOCUS_NONE
		button.button_pressed = v == camera.view
		button.pressed.connect(camera.set_view.bind(v))
		views.add_child(button)
		view_buttons[v] = button
	views.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 24)
	camera.view_changed.connect(_on_view_changed)
	channel = ChannelPanel.new()  # (always there, a fixed height: from under the status box to the view buttons)
	layer.add_child(channel)
	hud.append(channel)
	_channel_under = top
	_channel_over = views
	top.resized.connect(_fit_channel)
	views.resized.connect(_fit_channel)
	# (A method, not a lambda: the window outlives this view, and the connection must go with it.)
	get_viewport().size_changed.connect(_fit_channel, CONNECT_DEFERRED)
	_fit_channel.call_deferred()

	var foot := MarginContainer.new()  # (the whole screen, its foot kept clear of the buttons; clicks go through)
	foot.name = "ToastArea"
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	foot.add_theme_constant_override("margin_bottom", TOAST_ABOVE)
	layer.add_child(foot)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.alignment = BoxContainer.ALIGNMENT_END
	foot.add_child(column)
	toast_box = Style.panel(12)
	toast_box.name = "Toast"
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # (as wide as its words, centred; as tall as they wrap)
	toast_box.modulate.a = 0.0
	column.add_child(toast_box)
	toast = Style.label("", 19, Style.WORDS)
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_box.add_child(toast)

	system_map = SystemMap.new()
	system_map.ship_at = func() -> Vector3: return ship.position
	layer.add_child(system_map)
	system_map.picked.connect(_on_place_picked)
	system_map.closed.connect(_show_map.bind(null, false))
	galaxy_map = GalaxyMap.new()
	layer.add_child(galaxy_map)
	galaxy_map.picked.connect(_on_system_picked)
	galaxy_map.closed.connect(_show_map.bind(null, false))
	ship_panel = ShipPanel.new()
	layer.add_child(ship_panel)
	ship_panel.closed.connect(_show_map.bind(null, false))
	resonance_panel = ResonancePanel.new()
	layer.add_child(resonance_panel)
	resonance_panel.closed.connect(_resonance_done.bind(""))
	resonance_panel.picked.connect(func(r: Dictionary) -> void:
		_resonance_done("Now ringing in your ship: %s." % ShipSheet.resonance_words(r)))
	resonance_panel.left_behind.connect(func() -> void: _resonance_done("You leave %s's resonance behind." % system["name"]))
	log_panel = LogPanel.new()
	layer.add_child(log_panel)
	log_panel.closed.connect(_show_map.bind(null, false))
	log_panel.theme_asked.connect(func(id: String) -> void: Game.theme_player.play(game["galaxy"]["systems"].get(id, {})))
	place_panel = PlacePanel.new()
	layer.add_child(place_panel)
	place_panel.closed.connect(_show_map.bind(null, false))
	situation_panel = SituationPanel.new()
	layer.add_child(situation_panel)
	situation_panel.closed.connect(_show_map.bind(null, false))
	situation_panel.part_changed.connect(_on_part_changed)

	menu = GameMenu.new()
	menu.build("system")
	menu.back_to_games.connect(func() -> void: Game.to_title())
	menu.quit_pressed.connect(func() -> void: Game.quit())
	layer.add_child(menu)
