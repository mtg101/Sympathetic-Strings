extends GdUnitTestSuite
## The options, kept between games; and a saved game told in words for the title screen.

const Settings = preload("res://scripts/settings.gd")
const GameCard = preload("res://scripts/ui/game_card.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")

const PATH := "user://test_settings.cfg"


func before_test() -> void:
	Settings.use_file(PATH)


func after_test() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	Settings.use_file("user://settings.cfg")
	Settings.apply()


func test_options_start_at_their_defaults_and_are_kept() -> void:
	assert_float(float(Settings.value("view", "turn_speed"))).is_equal(1.0)
	Settings.change("view", "invert_y", true)
	Settings.reread()
	assert_bool(bool(Settings.value("view", "invert_y"))).is_true()


func test_a_game_is_told_in_words() -> void:
	var galaxy := Galaxy.make(2)
	var sheet := {"looks": "Grey and dented", "features": [{"feature": "A greenhouse", "drawback": "it needs sunlight"}]}
	var ship := {"name": "Moth", "description": "Small, brave, leaks a bit.", "sheet": sheet}
	var game := SaveStore.new_game(ship, galaxy, Galaxy.start(galaxy))
	assert_str(GameCard.short(game)).is_equal("Moth\nin Home · 0 jumps")
	var details := GameCard.details(game)
	assert_str(details).contains("\"Small, brave, leaks a bit.\"")
	assert_str(details).contains("Looks: Grey and dented")
	assert_str(details).contains("Feature: A greenhouse, but it needs sunlight")
	assert_str(details).contains("1 system known")


func test_a_ship_with_no_name_still_has_words() -> void:
	assert_str(GameCard.ship_name({"ship": {"name": "  "}})).is_equal("An unnamed ship")


func test_days_are_said_plainly() -> void:
	var now := 1_800_000_000
	assert_str(GameCard.day(now, now)).is_equal("today")
	assert_str(GameCard.day(now - 86400, now)).is_equal("yesterday")
	assert_str(GameCard.day(now - 3 * 86400, now)).is_equal("3 days ago")
	assert_str(GameCard.day(now - 40 * 86400, now)).contains("2026")
