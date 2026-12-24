extends GdUnitTestSuite
## The options, kept between games; and a saved game told in words for the title screen.

const Settings = preload("res://scripts/settings.gd")
const GameCard = preload("res://scripts/ui/game_card.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Style = preload("res://scripts/ui/style.gd")
const Hovers = preload("res://scripts/ui/hovers.gd")

const PATH := "user://test_settings.cfg"


func before_test() -> void:
	Settings.use_file(PATH)


func after_test() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	Settings.use_file("user://test/settings.cfg")  # (the test run's own: Game.use_test_folders)
	Settings.apply()


func test_options_start_at_their_defaults_and_are_kept() -> void:
	assert_float(float(Settings.value("view", "turn_speed"))).is_equal(1.0)
	Settings.change("view", "invert_y", true)
	Settings.reread()
	assert_bool(bool(Settings.value("view", "invert_y"))).is_true()


func test_the_windows_size_and_place_are_kept_between_plays() -> void:
	assert_object(Settings.value("window", "size")).is_equal(Vector2i.ZERO)  # (never left yet: the project's own size)
	Settings.change("window", "size", Vector2i(1700, 950))
	Settings.change("window", "position", Vector2i(120, 80))
	Settings.change("window", "maximized", true)
	Settings.reread()
	assert_object(Settings.value("window", "size")).is_equal(Vector2i(1700, 950))
	assert_object(Settings.value("window", "position")).is_equal(Vector2i(120, 80))
	assert_bool(Settings.value("window", "maximized")).is_true()


func test_a_game_is_told_in_words() -> void:
	var galaxy := Galaxy.make(2)
	var sheet := {"looks": "Grey and dented", "keynote": {"what": "A greenhouse", "cost": "it needs sunlight"}}
	var ship := {"name": "Moth", "description": "Small, brave, leaks a bit.", "sheet": sheet}
	var game := SaveStore.new_game(ship, galaxy, Galaxy.start(galaxy))
	assert_str(GameCard.short(game)).is_equal("Moth\nin Home · 0 jumps")
	var details := GameCard.details(game)
	assert_str(details).contains("\"Small, brave, leaks a bit.\"")
	assert_str(details).contains("Looks: Grey and dented")
	assert_str(details).contains("Keynote: A greenhouse, but it needs sunlight")
	assert_str(details).contains("1 system known")


func test_a_ship_with_no_name_still_has_words() -> void:
	assert_str(GameCard.ship_name({"ship": {"name": "  "}})).is_equal("An unnamed ship")


func test_days_are_said_plainly() -> void:
	var now := 1_800_000_000
	assert_str(GameCard.day(now, now)).is_equal("today")
	assert_str(GameCard.day(now - 86400, now)).is_equal("yesterday")
	assert_str(GameCard.day(now - 3 * 86400, now)).is_equal("3 days ago")
	assert_str(GameCard.day(now - 40 * 86400, now)).contains("2026")


func test_a_hover_is_a_card_with_a_heading_and_its_words() -> void:
	var made: PanelContainer = auto_free(Hovers.make_card("Keynote", "Your keynote: the one thing."))
	assert_str((made.find_child("HoverHeading", true, false) as Label).text).is_equal("Keynote")
	assert_str((made.find_child("HoverWords", true, false) as Label).text).is_equal("Your keynote: the one thing.")
	var plain: PanelContainer = auto_free(Hovers.make_card("", "Just words."))
	assert_object(plain.find_child("HoverHeading", true, false)).is_null()


func test_a_hover_belongs_to_the_nearest_control_with_words_and_gets_a_heading() -> void:
	var row: PanelContainer = auto_free(PanelContainer.new())
	Style.tip(row, "The whole sheet.", "The Patient Whaler")
	var inside := Label.new()
	inside.text = "The Patient Whaler, in Home"
	row.add_child(inside)
	assert_object(Hovers.hovered_owner(inside)).is_same(row)
	assert_str(Hovers.heading_for(row)).is_equal("The Patient Whaler")
	var button: Button = auto_free(Button.new())
	button.text = "Launch"
	assert_str(Hovers.heading_for(button)).is_equal("Launch")  # (its own words, being short)
	assert_object(Hovers.hovered_owner(null)).is_null()
	assert_float(float(ProjectSettings.get_setting("gui/timers/tooltip_delay_sec"))).is_greater(600.0)  # (Godot's own never shows)
