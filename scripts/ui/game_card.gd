extends RefCounted
## A saved game told in words, for the title screen: a line for the short list, and its full details
## for the hover.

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


## Everything worth knowing about a journey, for its hover.
static func details(game: Dictionary) -> String:
	var ship: Dictionary = game.get("ship", {})
	var sheet: Dictionary = ship.get("sheet", {})
	var where := progress(game)
	var lines := [ship_name(game), where.substr(0, 1).to_upper() + where.substr(1)]
	var described := str(ship.get("description", "")).strip_edges()
	if described != "":
		lines.append("\"%s\"" % (described if described.length() <= 220 else described.substr(0, 217) + "..."))
	for key in [["looks", "Looks"], ["personality", "Personality and voice"], ["wormhole_effect", "Wormhole effect"], ["hum", "Hum"]]:
		var said := str(sheet.get(key[0], "")).strip_edges()
		if said != "":
			lines.append("%s: %s" % [key[1], said])
	for feature in sheet.get("features", []):
		var drawback := str(feature.get("drawback", "")).strip_edges()
		lines.append("Feature: %s%s" % [str(feature.get("feature", "")), (", but " + drawback) if drawback != "" else ""])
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
