extends RefCounted
## The player's options, kept between games in user://settings.cfg: the sound's volume, and how the
## view turns. Read once and written whenever one changes (the Esc menu's Options).

const DEFAULTS := {
	"sound": {"volume": 0.8},
	"view": {"turn_speed": 1.0, "zoom_speed": 1.0, "invert_y": false},
}

## Where they're kept. Tests point this somewhere of their own.
static var kept_in := "user://settings.cfg"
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


## Puts the options into effect: the volume on the master bus.
static func apply() -> void:
	var volume := float(value("sound", "volume"))
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(0, volume <= 0.0)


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
