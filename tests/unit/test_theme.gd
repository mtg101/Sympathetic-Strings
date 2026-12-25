extends GdUnitTestSuite
## A system's theme (theme.gd, the composer, theme_player.gd): code's dice for its tempo and key, the words
## model saying only what plays each part, the composer making three parts each its own sound on the fake,
## the writer keeping them with the journey, and the player sounding each part by the trouble's facts: a lost
## part silent, one back at its level, a sour one bent.

const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const SystemTheme = preload("res://scripts/galaxy/theme.gd")
const Trouble = preload("res://scripts/galaxy/trouble.gd")
const SystemWords = preload("res://scripts/galaxy/system_words.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const Settings = preload("res://scripts/settings.gd")
const Makers = preload("res://scripts/ai/makers.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const FakeReadings = preload("res://scripts/ai/fake_readings.gd")
const ThemePlayer = preload("res://scripts/sound/theme_player.gd")
const GameMenu = preload("res://scripts/ui/game_menu.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")

const FOLDER := "user://test_theme_saves/"
const SOUNDS := "user://test_theme_sounds/"


func before_test() -> void:
	FakeTime.scale = 0.0
	SaveStore.folder = FOLDER
	Game.current = {}


func after_test() -> void:
	Game.system_writer.stop()
	Game.makers.stop()
	Game.theme_player.stop()
	FakeTime.scale = 1.0
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home
	Game.current = {}
	for file in DirAccess.get_files_at(SOUNDS):
		DirAccess.remove_absolute(SOUNDS.path_join(file))


func _system(game_seed: int) -> Dictionary:
	return Galaxy.system(game_seed, 0, "Home", Vector2.ZERO)


## A system with its theme made by the fake composer, its sounds in SOUNDS.
func _composed(game_seed: int) -> Dictionary:
	var sys := _system(game_seed)
	var made: Dictionary = await Game.makers.compose("test theme", SystemTheme.ask(sys, SOUNDS, "s0_theme"))
	assert_bool(made["ok"]).is_true()
	sys["theme"]["files"] = made["files"]
	return sys


func _written() -> void:
	for i in 400:
		if not Game.system_writer.busy():
			return
		await get_tree().process_frame


func test_every_system_rolls_its_tempo_and_key_from_its_mood() -> void:
	for game_seed in 40:
		var sys := _system(game_seed)
		var theme: Dictionary = sys["theme"]
		var mood: Array = SystemTheme.MOODS[sys["mood"]]
		assert_int(int(theme["bpm"])).is_between(int(mood[0]), int(mood[1]))
		assert_array(SystemTheme.NOTES).contains([str(theme["key"]).get_slice(" ", 0)])
		assert_array(["major", "minor"]).contains([str(theme["key"]).get_slice(" ", 1)])
		assert_str(JSON.stringify(theme)).is_equal(JSON.stringify(_system(game_seed)["theme"]))  # (the same seed, the same tune)
	for mood: String in Galaxy.MOODS:
		assert_bool(SystemTheme.MOODS.has(mood)).override_failure_message(mood).is_true()


func test_an_older_systems_other_rolls_stay_as_they_were() -> void:
	var sys := _system(7)
	var trouble_was := JSON.stringify(sys["trouble"])
	sys.erase("theme")
	Galaxy.fill(sys, 7)
	assert_bool(sys.has("theme")).is_true()
	assert_str(JSON.stringify(sys["trouble"])).is_equal(trouble_was)


func test_the_words_model_is_told_codes_facts_and_says_only_what_plays() -> void:
	var sys := _system(5)
	assert_array(SystemWords.left(sys)).contains(["theme"])
	var q := SystemWords.question(sys, "theme")
	var asked := str(q["messages"][-1]["content"])
	assert_str(asked).contains("%d beats a minute" % int(sys["theme"]["bpm"]))
	assert_str(asked).contains(str(sys["theme"]["key"]))
	assert_str(asked).contains(str(sys["mood"]))
	var bpm := int(sys["theme"]["bpm"])
	SystemWords.apply(sys, "theme", {"low": "a bowed bass  ", "high": "", "melody": "a glass harp", "melody_kind": "kazoo", "bpm": 300})
	assert_int(int(sys["theme"]["bpm"])).is_equal(bpm)  # (a fact it adds is never read)
	assert_dict(sys["theme"]["words"]).is_equal({"low": "a bowed bass", "middle": "a glass harp"})
	assert_str(str(sys["theme"]["track"])).is_empty()  # (a kind that isn't code's is dropped)
	assert_array(SystemWords.left(sys)).not_contains(["theme"])


func test_the_composer_is_asked_for_the_low_part_first_then_the_others_onto_it() -> void:
	var sys := _system(5)
	var plain := SystemTheme.ask(sys, SOUNDS, "s0_theme")
	assert_array(plain["parts"].map(func(p: Dictionary) -> String: return str(p["part"]))).is_equal(["low", "high", "middle"])
	assert_array(plain["parts"].map(func(p: Dictionary) -> String: return str(p["track"]))).is_equal(["bass", "percussion", "woodwinds"])
	assert_str(str(plain["parts"][0]["words"])).contains(str(SystemTheme.PLAIN["low"]))  # (no words model: code's plain instruments)
	assert_int(int(plain["seconds"])).is_equal(SystemTheme.SECONDS)
	SystemWords.apply(sys, "theme", {"low": "a bowed bass", "high": "struck bells", "melody": "a glass harp", "melody_kind": "keyboard"})
	var worded := SystemTheme.ask(sys, SOUNDS, "s0_theme")
	assert_str(str(worded["parts"][2]["words"])).contains("a glass harp").contains(str(sys["mood"]))
	assert_str(str(worded["parts"][2]["track"])).is_equal("keyboard")
	assert_int(int(worded["bpm"])).is_equal(int(sys["theme"]["bpm"]))


func test_the_fake_composer_makes_three_parts_each_a_looping_sound() -> void:
	var sys: Dictionary = await _composed(4)
	assert_bool(SystemTheme.made(sys)).is_true()
	for part: String in Trouble.PARTS:
		var stream := ThemePlayer.read(str(sys["theme"]["files"][part]))
		assert_object(stream).is_not_null()
		assert_float(stream.get_length()).is_greater(1.0)
		assert_int((stream as AudioStreamWAV).loop_mode).is_equal(AudioStreamWAV.LOOP_FORWARD)
	assert_str(str(Game.makers.composer.asked[-1]["key"])).is_equal(str(sys["theme"]["key"]))


func test_the_music_has_the_card_to_itself() -> void:
	var makers: Makers = auto_free(Makers.new())
	add_child(makers)
	await makers.paint("a picture", {"prompt": "a ship", "seed": 1, "reference": ""}, SOUNDS.path_join("p.png"))
	assert_bool(makers.painter.loaded).is_true()
	var made: Dictionary = await makers.compose("a theme", SystemTheme.ask(_system(2), SOUNDS, "s0_theme"))
	assert_bool(made["ok"]).is_true()
	assert_str(makers.card).is_equal("music")
	assert_bool(makers.painter.loaded).is_false()
	await makers.paint("another", {"prompt": "a ship", "seed": 2, "reference": ""}, SOUNDS.path_join("q.png"))
	assert_bool(makers.composer.loaded).is_false()  # (and it lets the card go for the next)


func test_the_writer_has_the_theme_made_and_keeps_it_with_the_journey() -> void:
	var game := Game.new_game({"name": "Moth"}, 11)
	var sys := Game.system()
	var heard := []
	var listen := func(id: String) -> void: heard.append(id)
	Game.system_writer.composed.connect(listen)
	Game.system_writer.write(game, sys)
	await _written()
	Game.system_writer.composed.disconnect(listen)
	assert_array(heard).is_equal(["s0"])
	var saved: Dictionary = SaveStore.load_game(str(game["id"]))["galaxy"]["systems"]["s0"]
	assert_bool(SystemTheme.made(saved)).is_true()
	assert_str(str(saved["theme"]["files"]["low"])).starts_with(SaveStore.made_folder(str(game["id"])))
	assert_str(str(Game.makers.composer.asked[-1]["parts"][0]["words"])).contains("a plain low drone")  # (the words model's instruments)
	var asks: int = Game.makers.composer.asked.size()
	Game.system_writer.write(game, sys)  # (made: never made twice)
	await _written()
	assert_int(Game.makers.composer.asked.size()).is_equal(asks)


func test_a_lost_part_is_silent_one_back_is_heard_and_a_sour_one_is_bent() -> void:
	var sys: Dictionary = await _composed(4)
	var parts: Array = sys["trouble"]["parts"]
	var heard: Dictionary = parts.filter(func(p: Dictionary) -> bool: return str(p["state"]) == "back")[0]
	var lost: Array = parts.filter(func(p: Dictionary) -> bool: return str(p["state"]) == "lost")
	assert_bool(Game.theme_player.play(sys)).is_true()
	for part: String in Trouble.PARTS:
		assert_bool(Game.theme_player.players[part].playing).is_true()  # (all three run in step, heard or not)
	assert_float(Game.theme_player.level(str(heard["part"]))).is_equal(1.0)
	assert_float(Game.theme_player.level(str(lost[0]["part"]))).is_equal(0.0)
	lost[0]["state"] = "back"
	lost[1]["state"] = "sour"
	Game.theme_player.play(sys)
	assert_float(Game.theme_player.level(str(lost[0]["part"]))).is_equal(1.0)
	assert_float(Game.theme_player.level(str(lost[1]["part"]))).is_between(0.5, 0.95)
	var bus := AudioServer.get_bus_index("Theme " + str(lost[1]["part"]))
	assert_bool(AudioServer.is_bus_effect_enabled(bus, 0)).is_true()
	assert_bool(AudioServer.is_bus_effect_enabled(AudioServer.get_bus_index("Theme " + str(heard["part"])), 0)).is_false()
	assert_str(AudioServer.get_bus_send(bus)).is_equal(Settings.MUSIC_BUS)
	Game.theme_player.stop()
	assert_str(Game.theme_player.playing).is_empty()


func test_a_theme_not_made_plays_nothing() -> void:
	assert_bool(Game.theme_player.play(_system(4))).is_false()
	assert_str(Game.theme_player.playing).is_empty()


func test_the_system_plays_its_theme_once_its_made_and_a_part_back_is_heard() -> void:
	Game.new_game({"name": "Moth"}, 11)
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	await _written()
	assert_str(Game.theme_player.playing).is_not_empty()
	assert_str(view.toast.text).contains("music")
	var lost: Dictionary = view.system["trouble"]["parts"].filter(func(p: Dictionary) -> bool: return str(p["state"]) == "lost")[0]
	assert_float(Game.theme_player.level(str(lost["part"]))).is_equal(0.0)
	lost["state"] = "back"
	view._on_part_changed(lost)
	assert_float(Game.theme_player.level(str(lost["part"]))).is_equal(1.0)


func test_the_options_have_a_level_for_the_music() -> void:
	var menu: GameMenu = auto_free(GameMenu.new())
	menu.build("system")
	add_child(menu)
	assert_object(menu.music).is_not_null()
	menu.music.value = 0.4
	assert_float(float(Settings.value("sound", "music"))).is_equal_approx(0.4, 0.001)
	assert_float(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(Settings.MUSIC_BUS)))).is_equal_approx(0.4, 0.01)
	Settings.change("sound", "music", Settings.DEFAULTS["sound"]["music"])
