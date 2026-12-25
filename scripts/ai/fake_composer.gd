extends "res://scripts/ai/composer.gd"
## The fake composer: a stand-in theme made in code, three short parts in the asked tempo and key (a bass
## note pulsing on the beat, ticks between the beats, a few notes of the key's scale), each written as a WAV
## file so playing them is the same as playing real ones. The same ask always gives the same sounds. Takes
## its time (fake_time.gd).

const FakeTime = preload("res://scripts/ai/fake_time.gd")
const RATE := 11025
## How many beats a stand-in part lasts (it loops).
const BEATS := 8
const NOTES := ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]

## Every ask, in order (tests read what the composer was told).
var asked: Array = []
var loaded := false
var _stops := 0
var _loading := false


func describe() -> String:
	return "fake composer"


func loading() -> String:
	return "Loading the composer" if _loading else ""


func unload() -> void:
	loaded = false


func stop() -> void:
	_stops += 1


func compose(ask: Dictionary) -> Dictionary:
	var started := Time.get_ticks_msec()
	var was := _stops
	var stopped := func() -> bool: return _stops != was
	asked.append(ask.duplicate(true))
	if not loaded:
		_loading = true
		var got := await FakeTime.pause(self, "load_music", stopped)
		_loading = false
		if not got:
			return {"ok": false, "files": {}, "error": STOPPED, "ms": Time.get_ticks_msec() - started}
		loaded = true
	if not await FakeTime.pause(self, "music", stopped):
		return {"ok": false, "files": {}, "error": STOPPED, "ms": Time.get_ticks_msec() - started}
	var folder := str(ask["out"])
	DirAccess.make_dir_recursive_absolute(folder)
	var files := {}
	for part in ask.get("parts", []):
		var path := folder.path_join("%s_%s.wav" % [ask["name"], part["part"]])
		var saved := sound(str(part["part"]), int(ask.get("bpm", 90)), str(ask.get("key", "C major")), int(ask.get("seed", 0))).save_to_wav(path)
		if saved != OK:
			return {"ok": false, "files": {}, "error": "couldn't save the %s part (error %d)" % [part["part"], saved], "ms": Time.get_ticks_msec() - started}
		files[str(part["part"])] = path
	return {"ok": true, "files": files, "error": "", "ms": Time.get_ticks_msec() - started}


## One part's stand-in sound: BEATS beats at the tempo, in the key.
static func sound(part: String, bpm: int, key: String, from_seed: int) -> AudioStreamWAV:
	var beat := 60.0 / float(maxi(bpm, 30))
	var frames := int(beat * BEATS * RATE)
	var root := 55.0 * pow(2.0, float(maxi(NOTES.find(key.get_slice(" ", 0)), 0)) / 12.0)
	var scale: Array = [0, 2, 3, 5, 7, 8, 10] if key.ends_with("minor") else [0, 2, 4, 5, 7, 9, 11]
	var rng := RandomNumberGenerator.new()
	rng.seed = from_seed + part.hash()
	var tune: Array = range(BEATS).map(func(_i: int) -> int: return int(scale[rng.randi_range(0, scale.size() - 1)]))
	var data := PackedByteArray()
	data.resize(frames * 2)
	for i in frames:
		var t := float(i) / RATE
		var in_beat := fmod(t, beat) / beat
		var v := 0.0
		match part:
			"low":
				v = sin(TAU * root * t) * (1.0 - in_beat) * 0.6
			"high":
				v = rng.randf_range(-1.0, 1.0) * maxf(0.0, 1.0 - fmod(in_beat * 2.0, 1.0) * 6.0) * 0.4
			_:
				var note := root * 4.0 * pow(2.0, float(tune[int(t / beat) % BEATS]) / 12.0)
				v = sin(TAU * note * t) * sin(PI * in_beat) * 0.4
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	return wav
