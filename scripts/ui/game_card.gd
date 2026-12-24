extends RefCounted
## A saved game told in words, for the title screen: a line for the short list, and its full details
## for the hover.

const ShipSheet = preload("res://scripts/ship/ship_sheet.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")


## The ship's name, or a stand-in if it has none.
static func ship_name(game: Dictionary) -> String:
	var given := str(game.get("ship", {}).get("name", "")).strip_edges()
	return given if given != "" else "An unnamed ship"


## Where the game's got to, in a few words: "in Home · 0 jumps".
static func progress(game: Dictionary) -> String:
	var jumps := int(game.get("jumps", 0))
	var here := str(game.get("galaxy", {}).get("systems", {}).get(str(game.get("where", {}).get("system", "")), {}).get("name", "?"))
	return "in %s · %d %s" % [here, jumps, "jump" if jumps == 1 else "jumps"]


## The short list's two lines.
static func short(game: Dictionary) -> String:
	return "%s\n%s" % [ship_name(game), progress(game)]


## All journeys' two lines: the ship, then where it's got to and when it was last played.
static func summary(game: Dictionary) -> String:
	return "%s\n%s · played %s" % [ship_name(game), progress(game), day(int(game.get("last_played", 0)))]


## Everything worth knowing about a journey, for its hover (named: with the ship's name first; a hover
## card has it as its heading).
static func details(game: Dictionary, named := true) -> String:
	var ship: Dictionary = game.get("ship", {})
	var sheet: Dictionary = ship.get("sheet", {})
	var where := progress(game)
	var lines := [ship_name(game)] if named else []
	lines.append(where.substr(0, 1).to_upper() + where.substr(1))
	var described := str(ship.get("description", "")).strip_edges()
	if described != "":
		lines.append("\"%s\"" % (described if described.length() <= 220 else described.substr(0, 217) + "..."))
	for key in ShipSheet.FIELDS + ShipSheet.OLD_FIELDS:
		var said := str(sheet.get(key[0], "")).strip_edges()
		if said != "":
			lines.append("%s: %s" % [key[1], said])
	var note := ShipSheet.keynote(ship)
	if not note.is_empty():
		lines.append("Keynote: " + ShipSheet.double_edged(str(note["what"]), str(note.get("cost", ""))))
	for feature in ShipSheet.earlier_features(ship):
		lines.append("Also: " + ShipSheet.double_edged(str(feature.get("feature", "")), str(feature.get("drawback", ""))))
	var earned := ShipSheet.resonances(ship)
	if not earned.is_empty():
		lines.append("%d of %d resonances" % [earned.size(), ShipSheet.MAX_RESONANCES])
	var known: Array = game.get("galaxy", {}).get("known", [])
	var systems := "system" if known.size() == 1 else "systems"
	lines.append("%d %s known · started %s · played %s" % [known.size(), systems, day(int(game.get("created", 0))), day(int(game.get("last_played", 0)))])
	return "\n".join(lines)


## A day said plainly: "today", "yesterday", "3 days ago", or the date.
static func day(unix: int, now := -1) -> String:
	var today := int(Time.get_unix_time_from_system()) if now < 0 else now
	var days := (_day_number(today) - _day_number(unix))
	if days <= 0:
		return "today"
	if days == 1:
		return "yesterday"
	if days < 7:
		return "%d days ago" % days
	var d := Time.get_date_dict_from_unix_time(unix)
	return "%d %s %d" % [d["day"], ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][int(d["month"]) - 1], d["year"]]


static func _day_number(unix: int) -> int:
	return floori(unix / 86400.0)
