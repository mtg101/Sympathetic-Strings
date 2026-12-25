extends Node
## A system's theme, played (Game's child: Game.theme_player; concept: "Themes"): its three parts, each its
## own sound, started together and looping in step. Code makes the puzzle: a lost part is silent, a part
## that's back plays at its level, a sour one plays a little under and out of tune; which is which is the
## trouble's facts (theme.gd's levels and sour), never the music model's. A part coming back swells in.
## Each part on a bus of its own ("Theme low" and so on, where the sour one's bent), all sent to the Music
## bus, whose level is the player's (settings.gd).
##
##   Game.theme_player.play(sys)   # the system's theme, if it's made: started, or its levels set again
##   Game.theme_player.stop()      # faded away (a jump, the title)

const Settings = preload("res://scripts/settings.gd")
const SystemTheme = preload("res://scripts/galaxy/theme.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const RunLog = preload("res://scripts/util/run_log.gd")

## Seconds for a part to swell in or fade away.
const SWELL := 3.0
## How far a sour part's bent (1: in tune): about a third of a semitone flat.
const BENT := 0.98

## Each part's player, by part.
var players := {}
## What's playing: the three files' paths joined ("" nothing).
var playing := ""
var _fades := {}


func _init() -> void:
	name = "ThemePlayer"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # (the music carries on under the Esc menu, as the hum does)
	Settings.bus(Settings.MUSIC_BUS)
	for part: String in Trouble.PARTS:
		var bus := Settings.bus(_bus(part), Settings.MUSIC_BUS)
		if AudioServer.get_bus_effect_count(bus) == 0:
			var bend := AudioEffectPitchShift.new()
			bend.pitch_scale = BENT
			AudioServer.add_bus_effect(bus, bend)
			AudioServer.set_bus_effect_enabled(bus, 0, false)
		var player := AudioStreamPlayer.new()
		player.bus = _bus(part)
		player.volume_linear = 0.0
		add_child(player)
		players[part] = player
	Settings.apply()


## Plays a system's theme, if it's made (false if not: nothing changes). Already playing, only its parts'
## levels are set again, by the trouble as it stands now.
func play(sys: Dictionary) -> bool:
	if not SystemTheme.made(sys):
		return false
	var files: Dictionary = sys["theme"]["files"]
	var key := "|".join(Trouble.PARTS.map(func(part: String) -> String: return str(files[part])))
	if key != playing:
		var streams := {}
		for part: String in Trouble.PARTS:
			streams[part] = read(str(files[part]))
			if streams[part] == null:
				RunLog.write("theme_unread", {"file": files[part]})
				return false
		for part: String in Trouble.PARTS:  # (all three started in the same frame, so they stay in step)
			_fade(part, 0.0, 0.0)
			players[part].stream = streams[part]
			players[part].play()
		playing = key
		RunLog.write("theme_playing", {"system": sys.get("id", ""), "levels": SystemTheme.levels(sys)})
	var levels := SystemTheme.levels(sys)
	var sour := SystemTheme.sour(sys)
	for part: String in Trouble.PARTS:
		AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index(_bus(part)), 0, part in sour)
		_fade(part, float(levels.get(part, 0.0)), SWELL)
	return true


## The theme faded away and stopped.
func stop() -> void:
	if playing == "":
		return
	playing = ""
	for part: String in Trouble.PARTS:
		_fade(part, 0.0, SWELL * 0.5, true)


## How loud a part's being played now, or is on its way to (0 to 1).
func level(part: String) -> float:
	return float(_fades.get(part, {}).get("to", 0.0))


## A part's sound read from its file, looping: the composer's Ogg, or the fake's WAV. null if it can't be read.
static func read(path: String) -> AudioStream:
	if not FileAccess.file_exists(path):
		return null
	if path.get_extension() == "wav":
		var wav := AudioStreamWAV.load_from_file(path)
		if wav != null:
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			wav.loop_end = int(wav.get_length() * wav.mix_rate)
		return wav
	var ogg := AudioStreamOggVorbis.load_from_file(path)
	if ogg != null:
		ogg.loop = true
	return ogg


static func _bus(part: String) -> String:
	return "Theme " + part


func _fade(part: String, to: float, seconds: float, then_stop := false) -> void:
	if _fades.has(part) and _fades[part]["tween"] != null:
		(_fades[part]["tween"] as Tween).kill()
	var player: AudioStreamPlayer = players[part]
	var tween: Tween = null
	if seconds <= 0.0:
		player.volume_linear = to
	else:
		tween = create_tween()
		tween.tween_property(player, "volume_linear", to, seconds)
		if then_stop:
			tween.tween_callback(player.stop)
	_fades[part] = {"to": to, "tween": tween}
