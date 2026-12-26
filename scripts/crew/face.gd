extends PanelContainer
## A face, small and square: one of the crew's portraits (portrait.gd: painted in the yard's Crew step or in
## flight), or the ship's own picture for its AI, beside their lines on the ship's channel, on the Ship panel
## and on the yard's crew cards. Till a portrait's painted it's a plain stand-in, a dark square with "…" in it
## as the yard's picture tiles have (Russell, 26 Dec: not their initial, where an M or an F read as a gender
## called out), never a blank or a wait (golden rule 2).

const Style = preload("res://scripts/ui/style.gd")

## The most pictures kept loaded (emptied past this: a journey's faces are four).
const KEPT := 48

## Pictures already loaded, by file and what they were painted from (a file painted over is loaded afresh).
static var _textures := {}

var picture: TextureRect
var letter: Label
## The file shown ("" the stand-in).
var shown := ""


func _init(side := 40.0) -> void:
	name = "Face"
	custom_minimum_size = Vector2(side, side)
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.bg_color = Style.INK
	box.border_color = Style.EDGE
	box.set_border_width_all(1)
	box.set_corner_radius_all(4)
	box.set_content_margin_all(1)
	add_theme_stylebox_override("panel", box)
	letter = Style.label("", int(side * 0.45), Style.MUTED)
	letter.name = "Initial"
	letter.autowrap_mode = TextServer.AUTOWRAP_OFF
	letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(letter)
	picture = TextureRect.new()
	picture.name = "Portrait"
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.visible = false
	add_child(picture)


## Shows the picture in this file, or the stand-in if there's none ("" or not there). initial: "" when there's
## no one to show at all. of: what it was painted from, so a file painted over since is read again. waiting:
## one's being painted now.
func show_face(path: String, initial: String, of := "", waiting := false) -> void:
	var texture := texture_of(path, of)
	picture.texture = texture
	picture.visible = texture != null
	letter.visible = texture == null
	letter.text = "…" if initial != "" or waiting else ""  # (someone there, not yet painted; no one: an empty square)
	shown = path if texture != null else ""


## A picture file as a texture, kept once loaded (null: no file, or it can't be read).
static func texture_of(path: String, of := "") -> Texture2D:
	if path == "" or not FileAccess.file_exists(path):
		return null
	var key := path + "|" + of
	if _textures.has(key):
		return _textures[key]
	var image := Image.load_from_file(path)
	if image == null or image.is_empty():
		return null
	if _textures.size() >= KEPT:
		_textures.clear()
	_textures[key] = ImageTexture.create_from_image(image)
	return _textures[key]
