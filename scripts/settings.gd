extends RefCounted
## The player's options, kept between journeys in user://settings.cfg: the sound (all of it, the
## ship's hum and the systems' music each on a bus of its own, and quiet in the background), how the view turns and zooms, and the
## window's size and place as it was last left (Russell, 24 Dec: kept between plays; Game puts it back).
## Read once and written whenever one changes (the Esc menu's Options).

const DEFAULTS := {
	"sound": {"volume": 0.8, "hum": 0.7, "music": 0.8, "quiet_in_background": true},
	"view": {"turn_speed": 1.0, "zoom_speed": 1.0, "invert_y": false, "camera": "free", "calm_wormhole": false},
	"window": {"size": Vector2i.ZERO, "position": Vector2i.ZERO, "maximized": false},  # (size zero: never left yet, the project's own)
}

const HUM_BUS := "Hum"
const MUSIC_BUS := "Music"

## Where they're kept. Tests point this somewhere of their own.
static var kept_in := "user://settings.cfg"
## Whether the game's window is behind another (Game keeps it up to date): with quiet_in_background
## on, everything's muted then.
static var behind := false
static var _values := {}


## One option: settings.value("view", "turn_speed").
static func value(group: String, key: String) -> Variant:
	_ensure()
	return _values[group][key]


## Changes one option, keeps it and applies it.
static func change(group: String, key: String, now: Variant) -> void:
	_ensure()
	_values[group][key] = now
	var file := ConfigFile.new()
	for g in _values:
		for k in _values[g]:
			file.set_value(g, k, _values[g][k])
	file.save(kept_in)
	apply()


## Puts the options into effect: the volume on the master bus, the hum's on its own, and the whole
## game muted while it's behind another window (if that's wanted).
static func apply() -> void:
	var volume := float(value("sound", "volume"))
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(0, volume <= 0.0 or quiet_now())
	var hum := hum_bus()
	var level := float(value("sound", "hum"))
	AudioServer.set_bus_volume_db(hum, linear_to_db(maxf(level, 0.0001)))
	AudioServer.set_bus_mute(hum, level <= 0.0)
	var music := bus(MUSIC_BUS)
	var music_level := float(value("sound", "music"))
	AudioServer.set_bus_volume_db(music, linear_to_db(maxf(music_level, 0.0001)))
	AudioServer.set_bus_mute(music, music_level <= 0.0)


## Whether everything's muted for being behind another window.
static func quiet_now() -> bool:
	return behind and bool(value("sound", "quiet_in_background"))


## The hum's bus, made (sent to the master) the first time it's wanted.
static func hum_bus() -> int:
	return bus(HUM_BUS)


## A bus by name, made the first time it's wanted, sent to another (the master, or the music's for a theme's parts).
static func bus(called: String, send := "Master") -> int:
	var index := AudioServer.get_bus_index(called)
	if index == -1:
		index = AudioServer.bus_count
		AudioServer.add_bus(index)
		AudioServer.set_bus_name(index, called)
		AudioServer.set_bus_send(index, send)
	return index


## Reads them afresh at the next use.
static func reread() -> void:
	_values = {}


## Keeps them in another file from now on, read afresh (tests: never the player's own file).
static func use_file(file_path: String) -> void:
	kept_in = file_path
	_values = {}


## The file they're kept in.
static func kept_file() -> String:
	return kept_in


static func _ensure() -> void:
	if not _values.is_empty():
		return
	_values = DEFAULTS.duplicate(true)
	var file := ConfigFile.new()
	if file.load(kept_in) != OK:
		return
	for group in _values:
		for key in _values[group]:
			_values[group][key] = file.get_value(group, key, _values[group][key])
