extends "res://tests/assertions.gd"
## Headless tests for the Dungeon 3 logic model and seed validator.


func test_layout_has_eighteen_rooms_and_every_check_is_shuffleable() -> void:
	assert_eq(Dungeon3Logic.ROOMS.size(), 18, "18 rooms")
	assert_eq(Dungeon3Logic.placeable_check_ids().size(), 15, "14 checks plus the boss reward are shuffleable")
	assert_true(Dungeon3Logic.check_by_id("d3_item_vault_chest").get("placeable", false), "Galeleaf Fan chest shuffles")
	assert_true(Dungeon3Logic.check_by_id(Dungeon3Logic.BOSS_REWARD_CHECK).get("placeable", false), "boss reward shuffles")
	assert_eq(Dungeon3Logic.check_by_id("d3_hub_chest").get("requires_items", ["x"]), [], "hub check lists no extra gate")
	assert_eq(Dungeon3Logic.check_by_id("d3_item_vault_chest").get("requires_items", ["x"]), [], "item vault direct gate is the block puzzle")
	assert_eq(Dungeon3Logic.check_by_id("d3_boss_key_chest").get("requires_items", []), [Dungeon3Logic.ITEM_GALELEAF_FAN], "boss key direct gate is the Galeleaf Fan")
	assert_eq(Dungeon3Logic.check_by_id("d3_miniboss_chest").get("requires_items", []), [Dungeon3Logic.ITEM_GALELEAF_FAN], "mini-boss chest needs the Galeleaf Fan")


func test_vanilla_placement_is_beatable() -> void:
	var result := Dungeon3Validator.validate(Dungeon3Logic.vanilla_placement())
	assert_true(result["beatable"], "vanilla placement is beatable")
	assert_true(result["errors"].is_empty(), "vanilla placement has no adapter errors")
	assert_true(result["reachable_rooms"].has("d3_boss_room"), "vanilla search enters the boss room")
	assert_true(result["reachable_checks"].has("d3_item_vault_chest"), "vanilla Galeleaf Fan is reachable")
	assert_true(result["reachable_checks"].has("d3_boss_key_chest"), "vanilla Boss Key is reachable")
	assert_true(result["reachable_checks"].has("d3_north_fog_chest"), "vanilla Key 4 is reachable")
	assert_true(result["reachable_rooms"].has("d3_miniboss"), "vanilla search enters the mini-boss arena")
	assert_true(result["reachable_rooms"].has("d3_2f_vane"), "vanilla search reaches the Upper Vane Switch")


func test_vanilla_c2_checks_stay_closed_without_their_items() -> void:
	var result := Dungeon3Validator.validate(Dungeon3Logic.vanilla_placement())
	for check_id in Dungeon3Logic.C2_CHECKS:
		assert_true(result["unreachable_checks"].has(check_id), "vanilla %s needs its other item" % check_id)
	assert_eq(result["unreachable_checks"].size(), 3, "vanilla leaves only the three C2 checks unreachable")


func test_later_items_open_c2_checks() -> void:
	var result := Dungeon3Validator.validate(
		Dungeon3Logic.vanilla_placement(),
		{"starting_items": [
			Dungeon3Logic.ITEM_EMBERSEED,
			Dungeon3Logic.ITEM_VINE_WHIP,
			Dungeon3Logic.ITEM_TIDE_PEARL,
		]}
	)
	assert_true(result["beatable"], "vanilla stays beatable with later items")
	assert_true(result["unreachable_checks"].is_empty(), "later items open every Dungeon 3 check")


func test_key_stranded_behind_its_own_lock_is_unbeatable() -> void:
	var placed := Dungeon3Logic.vanilla_placement()
	placed["d3_west_key_chest"] = Dungeon3Logic.ITEM_FILLER
	placed["d3_east_lock_chest"] = Dungeon3Logic.ITEM_FILLER
	placed["d3_miniboss_chest"] = Dungeon3Logic.ITEM_FILLER
	placed["d3_north_fog_chest"] = Dungeon3Logic.ITEM_FILLER
	placed["d3_item_vault_chest"] = Dungeon3Logic.ITEM_SMALL_KEY
	placed["d3_hub_chest"] = Dungeon3Logic.ITEM_GALELEAF_FAN
	var result := Dungeon3Validator.validate(placed)
	assert_false(result["beatable"], "keys locked behind Lock 1 and Lock 2 with no starting key cannot open either lock")


func test_worst_case_key_use_still_scores_both_hub_locks() -> void:
	var result := Dungeon3Validator.validate(Dungeon3Logic.vanilla_placement())
	assert_true(result["reachable_rooms"].has("d3_east_lock"), "Lock 1 can be opened")
	assert_true(result["reachable_rooms"].has("d3_north_fog"), "Lock 2 can be opened")
	assert_true(result["reachable_rooms"].has("d3_ne_vault"), "Lock 3 can be opened")
	assert_true(result["reachable_rooms"].has("d3_boss_key"), "Lock 4 can be opened")


func test_drops_cannot_be_climbed() -> void:
	var start := Dungeon3Validator.search_reachability({}, [])
	assert_true(start["reachable_rooms"].has("d3_hub"), "hub is reachable on foot")
	assert_false(start["reachable_rooms"].has("d3_north_fog"), "Lock 2 stays shut with no key")
	assert_false(start["reachable_rooms"].has("d3_2f_vane"), "drop does not climb from the hub to 2F")
	var drop := Dungeon3Logic.gate_by_id("d3_drop_vane_fog")
	assert_true(Dungeon3Logic.gate_is_one_way(drop), "Upper Vane drop is one-way")
	var shortcut := Dungeon3Logic.gate_by_id("d3_shortcut_ne")
	assert_true(Dungeon3Logic.gate_is_one_way(shortcut), "northeast shortcut is one-way in logic")


func test_boss_needs_fan_vane_and_boss_key() -> void:
	var placed := Dungeon3Logic.vanilla_placement()
	placed["d3_boss_key_chest"] = Dungeon3Logic.ITEM_FILLER
	placed["d3_hub_chest"] = Dungeon3Logic.ITEM_BOSS_KEY
	var with_key := Dungeon3Validator.validate(placed)
	assert_true(with_key["reachable_rooms"].has("d3_boss_room"), "Boss Key in a sword check still needs the vane path")
	var no_fan := Dungeon3Logic.vanilla_placement()
	no_fan["d3_item_vault_chest"] = Dungeon3Logic.ITEM_FILLER
	var blocked := Dungeon3Validator.validate(no_fan)
	assert_false(blocked["reachable_rooms"].has("d3_boss_room"), "boss room stays shut without the Galeleaf Fan")
	assert_false(blocked["reachable_rooms"].has("d3_miniboss"), "mini-boss stays shut without the Galeleaf Fan")
