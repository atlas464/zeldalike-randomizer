extends "res://tests/assertions.gd"
## Headless tests for the Dungeon 2 logic model and seed validator.


func test_layout_has_sixteen_rooms_and_every_check_is_shuffleable() -> void:
	assert_eq(Dungeon2Logic.ROOMS.size(), 16, "16 rooms")
	assert_eq(Dungeon2Logic.placeable_check_ids().size(), 13, "12 checks plus the boss reward are shuffleable")
	assert_true(Dungeon2Logic.check_by_id("d2_item_chamber_chest").get("placeable", false), "Vine Whip chest shuffles")
	assert_true(Dungeon2Logic.check_by_id(Dungeon2Logic.BOSS_REWARD_CHECK).get("placeable", false), "boss reward shuffles")
	assert_eq(Dungeon2Logic.check_by_id("d2_hub_chest").get("requires_items", ["x"]), [], "hub check lists no extra gate")
	assert_eq(Dungeon2Logic.check_by_id("d2_boss_key_chest").get("requires_items", []), [Dungeon2Logic.ITEM_VINE_WHIP], "boss key direct gate is the Vine Whip")
	assert_eq(Dungeon2Logic.check_by_id("d2_miniboss_chest").get("requires_items", []), [Dungeon2Logic.ITEM_VINE_WHIP, Dungeon2Logic.ITEM_CANOPY_SWITCH], "mini-boss chest needs the counterweight and Vine Whip")


func test_vanilla_placement_is_beatable() -> void:
	var result := Dungeon2Validator.validate(Dungeon2Logic.vanilla_placement())
	assert_true(result["beatable"], "vanilla placement is beatable")
	assert_true(result["errors"].is_empty(), "vanilla placement has no adapter errors")
	assert_true(result["reachable_rooms"].has("d2_boss_room"), "vanilla search enters the boss room")
	assert_true(result["reachable_checks"].has("d2_item_chamber_chest"), "vanilla Vine Whip is reachable")
	assert_true(result["reachable_checks"].has("d2_boss_key_chest"), "vanilla Boss Key is reachable")
	assert_true(result["reachable_checks"].has("d2_2f_landing_chest"), "vanilla Key 3 is reachable")
	assert_true(result["reachable_rooms"].has("d2_miniboss"), "vanilla search enters the mini-boss arena")


func test_vanilla_c2_checks_stay_closed_without_their_items() -> void:
	var result := Dungeon2Validator.validate(Dungeon2Logic.vanilla_placement())
	for check_id in Dungeon2Logic.C2_CHECKS:
		assert_true(result["unreachable_checks"].has(check_id), "vanilla %s needs its other item" % check_id)
	assert_eq(result["unreachable_checks"].size(), 2, "vanilla leaves only the two C2 checks unreachable")


func test_later_items_open_c2_checks() -> void:
	var result := Dungeon2Validator.validate(
		Dungeon2Logic.vanilla_placement(),
		{"starting_items": [
			Dungeon2Logic.ITEM_EMBERSEED,
			Dungeon2Logic.ITEM_GALELEAF_FAN,
		]}
	)
	assert_true(result["beatable"], "vanilla stays beatable with later items")
	assert_true(result["unreachable_checks"].is_empty(), "later items open every Dungeon 2 check")


func test_key_stranded_behind_its_own_lock_is_unbeatable() -> void:
	var placed := Dungeon2Logic.vanilla_placement()
	placed["d2_se_key_chest"] = Dungeon2Logic.ITEM_FILLER
	placed["d2_east_ascent_chest"] = Dungeon2Logic.ITEM_FILLER
	placed["d2_2f_landing_chest"] = Dungeon2Logic.ITEM_FILLER
	placed["d2_item_chamber_chest"] = Dungeon2Logic.ITEM_SMALL_KEY
	placed["d2_nw_ledge_chest"] = Dungeon2Logic.ITEM_VINE_WHIP
	var result := Dungeon2Validator.validate(placed)
	assert_false(result["beatable"], "a key locked behind Lock 1 with no other key cannot open Lock 1")


func test_worst_case_key_use_still_scores_both_lock_orders() -> void:
	var result := Dungeon2Validator.validate(Dungeon2Logic.vanilla_placement())
	assert_true(result["reachable_rooms"].has("d2_item_chamber"), "Lock 2 can be opened")
	assert_true(result["reachable_rooms"].has("d2_counterweight"), "Lock 3 can be opened")
	assert_true(result["reachable_rooms"].has("d2_boss_key"), "Boss Key perch is reachable after Lock 3")


func test_drops_cannot_be_climbed() -> void:
	var start := Dungeon2Validator.search_reachability({}, [])
	assert_true(start["reachable_rooms"].has("d2_hub"), "hub is reachable on foot")
	assert_false(start["reachable_rooms"].has("d2_item_chamber"), "item-chamber drop does not climb to 2F")
	assert_false(start["reachable_rooms"].has("d2_boss_antechamber"), "antechamber shortcut does not open from East Ascent")
	var drop := Dungeon2Logic.gate_by_id("d2_drop_item_hub")
	assert_true(Dungeon2Logic.gate_is_one_way(drop), "item chamber hatch is one-way")
	var shortcut := Dungeon2Logic.gate_by_id("d2_shortcut_ante")
	assert_true(Dungeon2Logic.gate_is_one_way(shortcut), "antechamber shortcut is one-way in logic")


func test_boss_needs_switch_whip_and_boss_key() -> void:
	var placed := Dungeon2Logic.vanilla_placement()
	placed["d2_boss_key_chest"] = Dungeon2Logic.ITEM_FILLER
	placed["d2_hub_chest"] = Dungeon2Logic.ITEM_BOSS_KEY
	var with_key := Dungeon2Validator.validate(placed)
	assert_true(with_key["reachable_rooms"].has("d2_boss_room"), "Boss Key in a sword check still needs the switch path")
	var no_whip := Dungeon2Logic.vanilla_placement()
	no_whip["d2_item_chamber_chest"] = Dungeon2Logic.ITEM_FILLER
	var blocked := Dungeon2Validator.validate(no_whip)
	assert_false(blocked["reachable_rooms"].has("d2_boss_room"), "boss room stays shut without the Vine Whip")
	assert_false(blocked["reachable_rooms"].has("d2_miniboss"), "mini-boss stays shut without the Vine Whip")
