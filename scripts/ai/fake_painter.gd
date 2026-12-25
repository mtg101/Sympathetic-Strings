extends "res://scripts/ai/painter.gd"
## The fake painter: a placeholder picture drawn in code, a ship cut out on clear black (as the real
## painter's come, cut out in its own job), so the
## yard's pictures stage runs with no graphics card. The same ask always gives the same picture: its
## colour from the reference's (the picture being changed) if there is one, else from the
## words; its form (winged, round, boxy, a needle) and proportions from the seed, so the pictures of
## one ship are plainly different, as the real painter's seeds are. Takes its time
## (fake_time.gd).

const FakeTime = preload("res://scripts/ai/fake_time.gd")
const SIZE := 256

## Every ask, in order (tests read what the painter was told).
var asked: Array = []
var loaded := false
var _stops := 0
var _loading := false


func describe() -> String:
	return "fake painter"


func loading() -> String:
	return "Loading the painter" if _loading else ""


func unload() -> void:
	loaded = false


func stop() -> void:
	_stops += 1


func paint(ask: Dictionary, out_path: String) -> Dictionary:
	var started := Time.get_ticks_msec()
	var was := _stops
	var stopped := func() -> bool: return _stops != was
	asked.append(ask.duplicate(true))
	if not loaded:
		_loading = true
		var got := await FakeTime.pause(self, "load_painter", stopped)
		_loading = false
		if not got:
			return {"ok": false, "path": "", "error": STOPPED, "ms": Time.get_ticks_msec() - started}
		loaded = true
	if not await FakeTime.pause(self, "painter", stopped):
		return {"ok": false, "path": "", "error": STOPPED, "ms": Time.get_ticks_msec() - started}
	var picture := draw(str(ask.get("prompt", "")), int(ask.get("seed", 0)), str(ask.get("reference", "")))
	if not bool(ask.get("cut", true)):
		picture = map(str(ask.get("prompt", "")), int(ask.get("width", SIZE)), int(ask.get("height", SIZE)))
	DirAccess.make_dir_recursive_absolute(out_path.get_base_dir())
	var saved := picture.save_png(out_path)
	if saved != OK:
		return {"ok": false, "path": "", "error": "couldn't save the picture (error %d)" % saved, "ms": Time.get_ticks_msec() - started}
	return {"ok": true, "path": out_path, "error": "", "ms": Time.get_ticks_msec() - started}


## A planet's placeholder map: soft patches of two colours from the words, drawn small and scaled up.
static func map(prompt: String, width: int, height: int) -> Image:
	var low := Color.from_hsv(float(absi(hash(prompt)) % 1000) / 1000.0, 0.5, 0.45)
	var high := low.lightened(0.45)
	var noise := FastNoiseLite.new()
	noise.seed = hash(prompt)
	noise.frequency = 0.08
	var image := Image.create(96, 48, false, Image.FORMAT_RGB8)
	for y in 48:
		for x in 96:
			image.set_pixel(x, y, low.lerp(high, clampf(noise.get_noise_2d(x, y) + 0.5, 0.0, 1.0)))
	image.resize(width, height, Image.INTERPOLATE_BILINEAR)
	return image


## The placeholder: a hull, swept wings and engine glow, side on, on a dark ground with a faint band.
static func draw(prompt: String, picture_seed: int, reference: String) -> Image:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(prompt) ^ (picture_seed * 7919)
	var hull := Color.from_hsv(rng.randf(), 0.45, 0.8)
	var seen := average_colour(reference)
	if seen.a > 0.0:
		hull = seen.lerp(Color.from_hsv(rng.randf(), 0.5, 0.85), 0.15)  # (a change: still its picture's colour)
	else:
		hull = Color.from_hsv(fposmod(float(hash(prompt) % 1000) / 1000.0 + 0.17 * picture_seed, 1.0), 0.5, 0.85)  # (each its own colour)
	var form := picture_seed % 4  # (0 winged, 1 round, 2 boxy, 3 a needle)
	var trim := hull.darkened(0.45)
	var glow := Color(0.55, 0.8, 1.0)
	var length := rng.randf_range(0.55, 0.8) * SIZE
	var depth := rng.randf_range(0.12, 0.22) * SIZE
	var span := rng.randf_range(0.18, 0.32) * SIZE
	var sweep := rng.randf_range(0.1, 0.3) * SIZE
	if form == 1:
		length = rng.randf_range(0.4, 0.5) * SIZE
		depth = length
	elif form == 2:
		depth = rng.randf_range(0.3, 0.4) * SIZE
	elif form == 3:
		length = 0.85 * SIZE
		depth = 0.06 * SIZE
	var centre := Vector2(SIZE * 0.5, SIZE * 0.52)
	var image := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	for y in SIZE:
		for x in SIZE:
			var p := Vector2(x, y)
			var colour := Color(0, 0, 0, 0)  # (cut away: clear, black beneath, as BiRefNet's cut leaves it)
			var d := (p - centre) / Vector2(length * 0.5, depth * 0.5)
			var wing_x := p.x - (centre.x - sweep * 0.5)
			var in_wing := wing_x > 0.0 and wing_x < sweep + 30.0 and p.y > centre.y and p.y < centre.y + span * (1.0 - wing_x / (sweep + 30.0))
			if in_wing and form == 0:
				colour = trim
			var inside := d.length() < 1.0
			if form == 2:
				inside = absf(d.x) < 0.8 and absf(d.y) < 1.0
			if inside:
				colour = hull.darkened(0.25 * d.y)  # (lit from above)
			if (p - (centre + Vector2(length * 0.52, 0))).length() < depth * 0.25:
				colour = glow
			image.set_pixel(x, y, colour)
	return image


## The average colour of a picture's lit parts (Color with alpha 0 if there's no picture or nothing lit).
static func average_colour(path: String) -> Color:
	if path == "" or not FileAccess.file_exists(path):
		return Color(0, 0, 0, 0)
	var image := Image.load_from_file(path)
	if image == null or image.is_empty():
		return Color(0, 0, 0, 0)
	var sum := Color(0, 0, 0, 0)
	var count := 0
	for y in range(0, image.get_height(), 4):
		for x in range(0, image.get_width(), 4):
			var c := image.get_pixel(x, y)
			if c.a > 0.5 and c.v > 0.25:
				sum += c
				count += 1
	if count == 0:
		return Color(0, 0, 0, 0)
	return Color(sum.r / count, sum.g / count, sum.b / count, 1.0)
