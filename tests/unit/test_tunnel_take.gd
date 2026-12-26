extends GdUnitTestSuite
## A ship's own take on the wormhole tunnel (tunnel_take.gd; asked by system_writer.gd, used by system_view.gd's
## jump and tunnel.gd): only code's choices kept from an answer, a wormhole's own roll leaned and shaped by them
## and never replaced, two tries at most, nothing asked with no words written, the captain's words untouched,
## and on the fake makers a new journey's ship given its take while its first system's written. And the yard's
## Wormhole stage (tunnel_stage.gd): five takes on the words, no two alike, the words' own reading kept in each
## and code's dice varying the rest, one picked going with the ship and nothing then asked in flight.

const TunnelTake = preload("res://scripts/ship/tunnel_take.gd")
const Tunnel = preload("res://scripts/space/tunnel.gd")
const Galaxy = preload("res://scripts/galaxy/galaxy.gd")
const Jump = preload("res://scripts/galaxy/jump.gd")
const SaveStore = preload("res://scripts/save/save_store.gd")
const FakeTime = preload("res://scripts/ai/fake_time.gd")
const SYSTEM_SCENE := preload("res://scenes/system.tscn")
const YARD_SCENE := preload("res://scenes/yard.tscn")

const FOLDER := "user://test_tunnel_take_saves/"
const WORDS := "Folds space into a gold box and steps through it"


func before_test() -> void:
	FakeTime.scale = 0.0
	SaveStore.folder = FOLDER
	Game.current = {}


func after_test() -> void:
	Game.system_writer.stop()
	Game.makers.stop()
	Game.tunnel.finish()
	FakeTime.scale = 1.0
	for game in SaveStore.list_games():
		SaveStore.delete_game(str(game["id"]))
	SaveStore.folder = SaveStore.home
	Game.current = {}


func _ship(words := WORDS) -> Dictionary:
	return {"name": "Moth", "description": "A black cube.", "sheet": {"wormhole_effect": words}}


func _asked() -> int:
	return (Game.makers.words.asked as Array).filter(func(q: Dictionary) -> bool: return q["title"] == "tunnel take").size()


func _look() -> Dictionary:
	var galaxy := Galaxy.make(4)
	var home: Dictionary = galaxy["systems"]["s0"]
	return Jump.tunnel_look(galaxy, home, galaxy["systems"][Jump.through(galaxy, home, "w1")])


func test_the_question_gives_the_captains_words_and_only_codes_choices() -> void:
	var q := TunnelTake.question(_ship())
	assert_str(str(q["messages"][1]["content"])).contains(WORDS)
	var props: Dictionary = q["schema"]["properties"]
	assert_array(props["opening"]["enum"]).is_equal(TunnelTake.OPENINGS.keys())
	assert_array(props["colour"]["enum"]).contains([TunnelTake.PLAIN, "gold"])
	assert_int(int(props["effects"]["maxItems"])).is_equal(TunnelTake.MOST_EFFECTS)


func test_an_answer_keeps_only_whats_on_codes_lists() -> void:
	var ship := _ship()
	var take := TunnelTake.read(ship, {"opening": "Fold", "colour": "puce", "pace": "fast", "twist": "as it comes",
		"effects": ["flat sides", "lasers", "rings", "sparks"], "sides": 40, "sound": "screaming"})
	assert_str(str(take["opening"])).is_equal("fold")
	assert_bool(take.has("colour")).is_false()  # (not a colour of code's: left as it comes)
	assert_str(str(take["pace"])).is_equal("fast")
	assert_bool(take.has("twist")).is_false()
	assert_array(take["effects"]).is_equal(["flat sides", "rings"])  # (two at most, and only code's)
	assert_int(int(take["sides"])).is_equal(8)
	assert_bool(take.has("sound")).is_false()
	assert_dict(TunnelTake.read(ship, "nonsense")).is_empty()


func test_a_take_leans_and_shapes_a_wormholes_own_roll_and_an_empty_one_changes_nothing() -> void:
	var its := _look()
	var plain := TunnelTake.applied(its, {"name": "Plain"})
	for part: String in its:
		assert_that(plain[part]).is_equal(its[part])
	assert_int(int(plain["opening"])).is_equal(0)
	var ship := _ship()
	ship["tunnel_take"] = {"from": WORDS, "colour": "gold", "pace": "slow", "twist": "wild", "path": "straight", "streaks": "fine",
		"effects": ["flat sides", "sparks"], "sides": 4, "opening": "fold", "sound": "rising"}
	var taken := TunnelTake.applied(its, ship)
	var gold: Color = TunnelTake.COLOURS["gold"]
	var rolled: Color = its["colour"]
	var now: Color = taken["colour"]
	assert_bool(now.is_equal_approx(gold)).is_false()  # (leaned to it, not replaced by it: the wormhole's own still shows)
	var off := func(c: Color) -> float: return Vector3(c.r - gold.r, c.g - gold.g, c.b - gold.b).length()
	assert_float(off.call(now)).is_less_equal(off.call(rolled))
	assert_float(float(taken["speed"])).is_less(float(its["speed"]))
	assert_float(absf(float(taken["twist"]))).is_greater_equal(0.7)
	assert_float(float(taken["bend"])).is_less(float(its["bend"]))
	assert_float(float(taken["fineness"])).is_greater_equal(5.5)
	assert_float(float(taken["sides"])).is_equal(4.0)
	assert_float(float(taken["sparks"])).is_greater_equal(0.85)
	assert_that(taken["shift_colour"]).is_equal(its["shift_colour"])  # (what the ship says nothing about stays the wormhole's)
	assert_int(int(taken["opening"])).is_equal(3)
	assert_str(str(taken["sound"])).is_equal("rising")
	assert_str(TunnelTake.told(ship)).contains("unfolds as a square door").contains("leans gold").contains("4 flat sides")
	assert_str(TunnelTake.told({"name": "Plain"})).is_empty()


func test_two_useless_answers_and_its_left_as_it_comes_with_the_words_untouched() -> void:
	var ship := _ship()
	assert_bool(TunnelTake.settled(ship)).is_false()
	assert_bool(TunnelTake.apply(ship, null)).is_false()
	assert_bool(TunnelTake.apply(ship, {})).is_true()  # (the second and last try: settled, nothing changed)
	assert_int(int(ship["tunnel_asks"])).is_equal(TunnelTake.ASKS)
	assert_str(TunnelTake.told(ship)).is_empty()
	assert_str(str(ship["sheet"]["wormhole_effect"])).is_equal(WORDS)


func test_the_hum_takes_the_tunnel_each_ships_way() -> void:
	assert_float(Tunnel.strain_at("", 5.0)).is_equal(1.0)
	assert_float(Tunnel.strain_at("rising", 20.0)).is_greater(Tunnel.strain_at("rising", 1.0))
	assert_float(Tunnel.strain_at("falling", 12.0)).is_less(0.0)
	assert_float(Tunnel.strain_at("hushed", 9.0)).is_less(0.5)


func test_a_new_journeys_ship_gets_its_take_while_its_first_system_is_written_and_jumps_with_it() -> void:
	var was := _asked()
	var galaxy := Galaxy.make(4)
	Game.current = SaveStore.new_game(_ship(), galaxy, Galaxy.start(galaxy))
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	await assert_signal(Game.system_writer).wait_until(5000).is_emitted("taken")
	var ship: Dictionary = Game.current["ship"]
	assert_str(str(ship["tunnel_take"]["opening"])).is_equal("fold")  # (the fake words model's plain reading of the words)
	assert_str(str(ship["tunnel_take"]["colour"])).is_equal("gold")
	assert_str(str(ship["sheet"]["wormhole_effect"])).is_equal(WORDS)
	assert_str(str(SaveStore.load_game(str(Game.current["id"]))["ship"]["tunnel_take"]["opening"])).is_equal("fold")
	assert_int(_asked()).is_equal(was + 1)
	Game.tunnel.start([], TunnelTake.applied(_look(), ship))
	assert_int(int((Game.tunnel.screen.material as ShaderMaterial).get_shader_parameter("opening"))).is_equal(3)
	assert_float(float((Game.tunnel.screen.material as ShaderMaterial).get_shader_parameter("open"))).is_equal(0.0)
	await await_millis(200)
	assert_float(float((Game.tunnel.screen.material as ShaderMaterial).get_shader_parameter("open"))).is_greater(0.0)


func test_a_ship_with_no_wormhole_words_is_asked_nothing() -> void:
	var was := _asked()
	var galaxy := Galaxy.make(4)
	Game.current = SaveStore.new_game({"name": "Plain"}, galaxy, Galaxy.start(galaxy))
	var view: Node = auto_free(SYSTEM_SCENE.instantiate())
	add_child(view)
	await assert_signal(Game.system_writer).wait_until(5000).is_emitted("taken")
	assert_bool(TunnelTake.settled(Game.current["ship"])).is_true()
	assert_int(_asked()).is_equal(was)


func test_five_takes_keep_what_the_words_settle_and_codes_dice_vary_the_rest() -> void:
	var ship := _ship()
	var plain := TunnelTake.read(ship, {"opening": "fold", "colour": "gold", "pace": "fast", "effects": ["flat sides"], "sides": 4})
	var takes := TunnelTake.variants(ship, plain)
	assert_int(takes.size()).is_equal(TunnelTake.VARIANTS)
	assert_str(JSON.stringify(takes[0])).is_equal(JSON.stringify(plain))  # (the plain reading itself, first)
	var told := {}
	for take: Dictionary in takes:
		told[TunnelTake.told({"tunnel_take": take})] = true
		assert_str(str(take["from"])).is_equal(WORDS)
		assert_str(str(take["opening"])).is_equal("fold")  # (what the words settle is in every one)
		assert_str(str(take["colour"])).is_equal("gold")
		assert_array(take["effects"]).contains(["flat sides"])
		assert_int((take["effects"] as Array).size()).is_less_equal(TunnelTake.MOST_EFFECTS)
	assert_int(told.size()).is_equal(TunnelTake.VARIANTS)  # (no two alike)
	assert_str(JSON.stringify(takes)).is_equal(JSON.stringify(TunnelTake.variants(ship, plain)))  # (the same ship, the same five)
	var others := TunnelTake.variants(ship, plain, 1)
	assert_str(JSON.stringify(others)).is_not_equal(JSON.stringify(takes))  # (five others)
	assert_str(str(others[0]["opening"])).is_equal("fold")
	var slow := TunnelTake.read(ship, {"opening": "fold", "pace": "slow", "twist": "wild", "spoken_of": ["pace", "sound", "nonsense"]})
	assert_array(slow["spoken_of"]).is_equal(["pace"])  # (only what the reading itself chose, from code's list)
	for take: Dictionary in TunnelTake.variants(ship, slow) + TunnelTake.variants(ship, slow, 1):
		assert_str(str(take["pace"])).is_equal("slow")  # (what the words speak of is never rolled over: rule 4)
	var rolled := TunnelTake.variants({"name": "Plain"})
	assert_int(rolled.size()).is_equal(TunnelTake.VARIANTS)  # (no words, nothing read: five by code's dice alone)
	var q := TunnelTake.readings_question(ship, takes)
	assert_str(str(q["messages"][1]["content"])).contains(WORDS).contains("1. unfolds as a square door")
	TunnelTake.apply_readings(takes, {"readings": ["  Your box: four gold walls.\n", "", "A third"]})
	assert_str(str(takes[0]["reading"])).is_equal("Your box: four gold walls.")
	assert_bool(takes[1].has("reading")).is_false()
	assert_str(TunnelTake.told({"tunnel_take": takes[0]})).contains("4 flat sides")  # (the reading's beside its settings, not in their place)
	for part: String in Jump.tunnel_look(Galaxy.make(4), Galaxy.make(4)["systems"]["s0"], Galaxy.make(4)["systems"]["s0"]):
		assert_bool(TunnelTake.sample().has(part)).override_failure_message("the sample wormhole has no %s" % part).is_true()


func test_a_take_picked_in_the_yards_wormhole_stage_goes_with_the_ship_and_nothing_is_asked_in_flight() -> void:
	var yard: Node = auto_free(YARD_SCENE.instantiate())
	add_child(yard)
	for i in 120:  # (its opening ship's written first: the fields are greyed out till then)
		if not yard.writing:
			break
		await get_tree().process_frame
	assert_array(yard.strip.STAGES).contains(["Wormhole"])
	yard.fields["wormhole_effect"].text = WORDS
	assert_bool(yard.ship_from_fields().has("tunnel_take")).is_false()  # (none picked: read from the words in flight)
	yard.strip.go_to_wormhole()
	assert_str(yard.strip.stage).is_equal("wormhole")
	var stage: Node = yard.strip.tunnelling
	assert_array(stage.takes).is_empty()  # (blank tiles, marked as being made, till the five are ready)
	assert_bool(stage.buttons[0].disabled).is_true()
	assert_str(stage.buttons[0].text).is_equal("Making…")
	assert_bool(stage.screens[0].visible).is_false()
	for i in 300:
		if not stage.busy():
			break
		await get_tree().process_frame
	assert_bool(stage.busy()).is_false()
	assert_int(stage.takes.size()).is_equal(TunnelTake.VARIANTS)
	assert_bool(stage.screens[0].visible).is_true()
	assert_str(str(stage.takes[0]["opening"])).is_equal("fold")  # (the fake words model's plain reading, first)
	assert_str(stage.saids[0].text).is_equal("Your words, as take 1.")  # (the storyteller's line on it; its settings on hover)
	for take: Dictionary in stage.takes:
		assert_str(str(take["opening"])).is_equal("fold")
	assert_bool(stage.made()).is_true()  # (the first is picked for the player)
	assert_int(stage.chosen).is_equal(0)
	stage.pick(2)
	assert_bool(stage.buttons[2].button_pressed).is_true()
	var ship: Dictionary = yard.ship_from_fields()
	assert_str(str(ship["tunnel_take"]["opening"])).is_equal("fold")
	assert_str(JSON.stringify(ship["tunnel_take"])).is_equal(JSON.stringify(stage.takes[2]))
	assert_str(str(ship["sheet"]["wormhole_effect"])).is_equal(WORDS)  # (the captain's words as written)
	assert_bool(TunnelTake.settled(ship)).is_true()  # (nothing to ask in flight)
	var first := JSON.stringify(stage.takes)
	stage.again()
	for i in 300:
		if not stage.busy():
			break
		await get_tree().process_frame
	assert_int(stage.chosen).is_equal(0)  # (five others: the first of them picked for the player)
	assert_str(str(stage.note.text)).contains(WORDS)
	assert_str(JSON.stringify(stage.takes)).is_not_equal(first)
	stage.pick(0)
	yard.fields["wormhole_effect"].text = "Opens like an iris"
	assert_bool(yard.ship_from_fields().has("tunnel_take")).is_false()  # (made for other words: not this ship's, rule 4)
