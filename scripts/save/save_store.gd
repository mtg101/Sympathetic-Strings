extends RefCounted
## Saving and loading games. Each game (one galaxy and its ship) is one human-readable JSON file in
## user://saves/ (on Windows: %APPDATA%\Godot\app_userdata\Sympathetic Strings\saves\), named after
## its id, with what was made for it (pictures, models, themes) kept beside it in "<id>_made/".
##
## Writes are safe, as KTBT's: the new version goes to "<id>.json.tmp" first and is only then swapped
## in, so a crash mid-save can't spoil a game; if a crash leaves only the .tmp file, loading uses it.
##
## A game: {version, id, seed, created, last_played, ship, galaxy, where, jumps}.

const VERSION := 2  # (2: the ship's features became its keynote, 24 Dec 2026: ShipSheet.upgrade)
const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const RunLog = preload("res://scripts/util/run_log.gd")
const REQUIRED := ["id", "seed", "ship", "galaxy", "where"]

## Where saves live (home), and where they're read and written now: tests point folder somewhere else,
## and a test run moves home too (Game.use_test_folders), so they never touch real games.
static var home := "user://saves/"
static var folder := home


## A brand new game, not yet saved: the ship from the yard, the galaxy from galaxy.gd.
static func new_game(ship: Dictionary, galaxy: Dictionary, where: Dictionary) -> Dictionary:
	var now := _now()
	return {
		"version": VERSION,
		"id": make_id(str(ship.get("name", "")), now),
		"seed": int(galaxy.get("seed", 0)),
		"created": now,
		"last_played": now,
		"ship": ship.duplicate(true),
		"galaxy": galaxy.duplicate(true),
		"where": where.duplicate(true),
		"jumps": 0,
	}


## "The Patient Whaler" made at 1798000000 -> "the-patient-whaler-1798000000"
static func make_id(ship_name: String, when: int) -> String:
	var slug := ""
	for c in ship_name.to_lower():
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9"):
			slug += c
		elif not slug.ends_with("-") and slug != "":
			slug += "-"
	slug = slug.trim_suffix("-")
	if slug == "":
		slug = "ship"
	return "%s-%d" % [slug, when]


## Saves the game (and stamps last_played). Returns OK or the error.
static func save_game(game: Dictionary) -> Error:
	if str(game.get("id", "")) == "":
		return ERR_INVALID_PARAMETER  # not a whole game (nothing to name its file by): never written
	var made := DirAccess.make_dir_recursive_absolute(folder)
	if made != OK and not DirAccess.dir_exists_absolute(folder):
		return made
	game["last_played"] = _now()
	var path := _path(str(game["id"]))
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(game, "\t"))
	file.close()
	# Swap the new version in. (Remove first: renaming over a file isn't reliable everywhere.)
	if FileAccess.file_exists(path):
		var removed := DirAccess.remove_absolute(path)
		if removed != OK:
			return removed
	return DirAccess.rename_absolute(temp, path)


## The saved game with this id, or {} if it's missing or unreadable.
static func load_game(id: String) -> Dictionary:
	var path := _path(id)
	var game := _read(path)
	if game.is_empty():
		game = _read(path + ".tmp")  # a save that crashed just before being swapped in
	return game


## Every saved game, most recently played first. Unreadable files are skipped.
static func list_games() -> Array:
	var games := []
	if not DirAccess.dir_exists_absolute(folder):
		return games
	var seen := {}
	for file_name in DirAccess.get_files_at(folder):
		var id := file_name.trim_suffix(".tmp").trim_suffix(".json")
		if not (file_name.ends_with(".json") or file_name.ends_with(".json.tmp")) or seen.has(id):
			continue
		var game := load_game(id)
		if not game.is_empty():
			seen[id] = true
			games.append(game)
	games.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("last_played", 0)) > int(b.get("last_played", 0)))
	return games


## Deletes a game's save, any half-written copy and what was made for it. True if anything went.
static func delete_game(id: String) -> bool:
	if id == "" or id.contains("/") or id.contains(".."):
		return false
	var removed := false
	for path in [_path(id), _path(id) + ".tmp"]:
		if FileAccess.file_exists(path) and DirAccess.remove_absolute(path) == OK:
			removed = true
	_remove_tree(made_folder(id))
	return removed


## Where what was made for a game is kept, beside its save.
static func made_folder(id: String) -> String:
	return folder.path_join(id + "_made")


## A file made for a game (a picture, a model) copied into its made folder, keeping its name: the
## copy's path, or the path as it was if it couldn't be copied ("" stays "").
static func keep_made(id: String, path: String) -> String:
	if path == "" or not FileAccess.file_exists(path):
		return path
	var into := made_folder(id)
	DirAccess.make_dir_recursive_absolute(into)
	var kept := into.path_join(path.get_file())
	if path == kept or DirAccess.copy_absolute(path, kept) == OK:
		return kept
	RunLog.write("keep_made_failed", {"game": id, "path": path})  # (still in the yard's folder: lost when it's next emptied)
	push_warning("Couldn't keep %s beside the save" % path)
	return path


static func _remove_tree(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	for sub in DirAccess.get_directories_at(path):
		_remove_tree(path.path_join(sub))
	for file_name in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(file_name))
	DirAccess.remove_absolute(path)


static func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return {}
	for key in REQUIRED:
		if not parsed.has(key):
			return {}
	return upgrade(parsed)


## An older save brought up to date, read, never refused (concept: saves outlive the game's changes).
static func upgrade(game: Dictionary) -> Dictionary:
	if int(game.get("version", 1)) < 2:
		game["ship"] = ShipSheet.upgrade(game.get("ship", {}))
		game["version"] = 2
	Galaxy.fill_all(game.get("galaxy", {}))  # (the rolls added since it was saved: the mood, planets' kinds, the extras)
	return game


static func _path(id: String) -> String:
	return folder.path_join(id + ".json")


static func _now() -> int:
	return int(Time.get_unix_time_from_system())
