extends Node
## The ship's hum (concept: the ship sheet's "Hum"), made by code as it plays from a handful of
## numbers, so it needs no sound file and costs nothing to make. Never a steady tone (Russell,
## 24 Dec 2026: a fixed note gets annoying): three voices a little out of tune beat slowly against
## each other, the pitch wanders, each overtone swells and fades on its own slow cycle, the whole
## breathes on three cycles that never line up, and the top is softened with a breath of air under it.
## The title screen always uses this generic hum, the yard too till a hum's picked there. A ship's own
## hum is a sound the music model made from the captain's Hum words (hum_maker.gd): `use_ship` plays that
## file, looping, in this one's place, and the generic hum until there is one. Kept by Game, so it carries
## on between screens; louder and a little higher under thrust.
## On the "Hum" bus, with its own level in the options.

const Settings = preload("res://scripts/settings.gd")
const ThemePlayer = preload("res://scripts/sound/theme_player.gd")

const MIX_RATE := 22050.0
const CONTROL_FRAMES := 64  # the slow changes worked out every this many samples, eased in between
const GENERIC := {
	"pitch": 55.0,  # the base note (Hz)
	"overtones": [1.0, 0.45, 0.25, 0.12, 0.06],  # each overtone's level, the base note first
	"detune": 0.35,  # how far the other two voices sit from the first (Hz): the slow beating
	"drift": 0.012,  # how far the pitch wanders (a fraction of it)
	"shimmer": 0.35,  # how much each overtone swells and fades
	"breath": 0.18,  # how much the whole rises and falls
	"air": 0.05,  # the breath of noise under it
	"warmth": 0.6,  # 0 bright to 1 dark: how much of the top is softened
	"level": 0.5,
}
const BREATHS := [0.143, 0.091, 0.059]  # the breathing's cycles a second (about 7, 11 and 17 s): never in step
const MADE_LEVEL := 0.8  # a made hum's loudness at rest (the music server brings every one to the same level)
const EASE := 1.5  # how quickly it moves to a new sound or thrust (per second)

var sound := GENERIC.duplicate(true)  # what it's playing now
var thrust := 0.0  # 0 to 1: the ship's engines (system_view sets it)
var strain := 0.0  # 0 to 1: the ship pushing through a wormhole (the tunnel sets it): higher, wavering, beating hard
var player: AudioStreamPlayer
## A ship's own made hum, when one's playing: its file ("" the generated hum) and its player.
var file := ""
var made: AudioStreamPlayer
var _phases := [0.0, 0.0, 0.0]  # each voice's, in turns of its base note
var _shimmer_phases := []  # each overtone's swell
var _breath_phases := [0.0, 0.0, 0.0]
var _drift := 0.0  # where the pitch has wandered to (-1 to 1)
var _drift_to := 0.0
var _shown_thrust := 0.0
var _shown_strain := 0.0
var _strain_phase := 0.0
var _low := 0.0  # the softening filter's memory
var _air_low := 0.0
var _air_lower := 0.0
var _seed := 22222
var _controls := {}  # the slow values at the last control step: "pitch", "gains", "amp"


## The generated hum for a ship: the generic one, with any numbers of its own laid over (a ship's
## "hum_sound", the same numbers as GENERIC: nothing makes one now, since a ship's own hum is a made sound).
static func for_ship(ship: Dictionary) -> Dictionary:
	var own: Variant = ship.get("hum_sound", {})
	var mixed := GENERIC.duplicate(true)
	if own is Dictionary:
		mixed.merge(own, true)
	return mixed


func _ready() -> void:
	name = "ShipHum"
	process_mode = Node.PROCESS_MODE_ALWAYS  # (it keeps humming under the Esc menu's pause)
	var stream := AudioStreamGenerator.new()
	stream.mix_rate = MIX_RATE
	stream.buffer_length = 0.25
	player = AudioStreamPlayer.new()
	player.stream = stream
	player.bus = Settings.HUM_BUS
	add_child(player)
	made = AudioStreamPlayer.new()
	made.bus = Settings.HUM_BUS
	add_child(made)
	Settings.hum_bus()
	use(GENERIC)
	player.play()


## Plays this sound from now on (GENERIC, or for_ship's).
func use(next: Dictionary) -> void:
	file = ""
	if made != null:
		made.stop()
	sound = next.duplicate(true)
	thrust = 0.0
	_shimmer_phases.clear()
	for i in sound["overtones"].size():
		_shimmer_phases.append(i * 1.7)  # (each starts somewhere else in its swell)
	_controls = _slow_values(0.0)


## Plays a ship's own hum: its made sound if it has one that can be read, else the generated one (for_ship).
func use_ship(ship: Dictionary) -> void:
	if not use_file(str(ship.get("hum_file", ""))):
		use(for_ship(ship))


## Plays this made sound, looping, in the generated hum's place from now on. Whether it could be read.
func use_file(path: String) -> bool:
	if path != "" and path == file and made.playing:
		return true  # (already humming it: not started again, so it carries on through a jump)
	var stream := ThemePlayer.read(path) if path != "" else null
	if stream == null:
		return false
	thrust = 0.0
	file = path
	made.stream = stream
	made.pitch_scale = 1.0
	made.volume_linear = MADE_LEVEL
	made.play()
	return true


## The slow values a moment on (seconds since the last step): the pitch where it's wandered, each
## overtone's level in its swell, and the whole's loudness in its breathing.
func _slow_values(seconds: float) -> Dictionary:
	_seed = (_seed * 1103515245 + 12345) & 0x7fffffff
	if absf(_drift - _drift_to) < 0.02:  # (reached where it was wandering: a new somewhere)
		_drift_to = float(_seed % 2001) / 1000.0 - 1.0
	_drift = move_toward(_drift, _drift_to, seconds * 0.12)
	var gains := []
	for i in sound["overtones"].size():
		_shimmer_phases[i] = fmod(_shimmer_phases[i] + seconds * TAU * (0.05 + 0.031 * i), TAU)
		gains.append(float(sound["overtones"][i]) * (1.0 + sin(_shimmer_phases[i]) * float(sound["shimmer"])))
	var swell := 0.0
	for i in BREATHS.size():
		_breath_phases[i] = fmod(_breath_phases[i] + seconds * TAU * BREATHS[i], TAU)
		swell += sin(_breath_phases[i]) / BREATHS.size()
	_strain_phase = fmod(_strain_phase + seconds * TAU * 5.5, TAU)  # (a fast waver while it strains)
	var waver := sin(_strain_phase) * 0.5 + sin(_strain_phase * 0.37) * 0.5
	var amp := float(sound["level"]) * (1.0 + swell * float(sound["breath"])) * (1.0 + _shown_thrust * 0.6) / loudest(sound)
	amp *= 1.0 + _shown_strain * (0.35 + 0.2 * waver)
	var pitch := float(sound["pitch"]) * (1.0 + _drift * float(sound["drift"])) * (1.0 + _shown_thrust * 0.15)
	pitch *= 1.0 + _shown_strain * (0.3 + 0.03 * waver)
	return {"pitch": pitch, "gains": gains, "amp": amp}


## How loud the hum's tones can add up to at most, so a hum with more of them isn't louder for it.
static func loudest(hum: Dictionary) -> float:
	var total := 0.0
	for strength in hum["overtones"]:
		total += absf(float(strength))
	return maxf(total * (1.0 + float(hum["shimmer"])) * (1.0 + float(hum["breath"])), 0.001)


## One voice's tones at a phase (turns of its base note), each overtone at its gain.
static func voice(phase: float, gains: Array) -> float:
	var out := 0.0
	var n := 1.0
	for gain in gains:
		out += sin(TAU * phase * n) * float(gain)
		n += 1.0
	return out


func _process(delta: float) -> void:
	var playback := player.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		return
	_shown_thrust = lerpf(_shown_thrust, thrust, 1.0 - exp(-EASE * delta))
	_shown_strain = lerpf(_shown_strain, strain, 1.0 - exp(-EASE * delta))
	if file != "":  # (a made hum: louder and a little higher under thrust, higher still straining, as the generated one is)
		made.pitch_scale = (1.0 + _shown_thrust * 0.15) * (1.0 + _shown_strain * 0.3)
		made.volume_linear = MADE_LEVEL * (1.0 + _shown_thrust * 0.4) * (1.0 + _shown_strain * 0.35)
		return
	var detune := float(sound["detune"]) * (1.0 + _shown_strain * 8.0)  # (the voices beating hard against each other)
	var soften := lerpf(0.5, 0.06, float(sound["warmth"]))  # (the filter's pull each sample: lower is darker)
	var air := float(sound["air"])
	var frames := playback.get_frames_available()
	var done := 0
	while done < frames:
		var before: Dictionary = _controls
		_controls = _slow_values(CONTROL_FRAMES / MIX_RATE)
		var block := mini(CONTROL_FRAMES, frames - done)
		for i in block:
			var k := float(i) / CONTROL_FRAMES  # (eased from the last step's values to this one's)
			var pitch := lerpf(before["pitch"], _controls["pitch"], k)
			var gains := []
			for g in before["gains"].size():
				gains.append(lerpf(before["gains"][g], _controls["gains"][g], k))
			var tones := (voice(_phases[0], gains) + voice(_phases[1], gains) * 0.8 + voice(_phases[2], gains) * 0.7) / 2.5
			_phases[0] = fmod(_phases[0] + pitch / MIX_RATE, 1.0)
			_phases[1] = fmod(_phases[1] + (pitch + detune) / MIX_RATE, 1.0)
			_phases[2] = fmod(_phases[2] + (pitch - detune * 0.7) / MIX_RATE, 1.0)
			_seed = (_seed * 1103515245 + 12345) & 0x7fffffff  # (the air's own noise: no shared dice)
			var noise := float(_seed) / 1073741824.0 - 1.0
			_air_low = lerpf(_air_low, noise, 0.12)
			_air_lower = lerpf(_air_lower, _air_low, 0.03)
			_low = lerpf(_low, tones, soften)
			var value := (_low + (_air_low - _air_lower) * air * 3.0) * lerpf(before["amp"], _controls["amp"], k)
			playback.push_frame(Vector2(value, value))
		done += block
