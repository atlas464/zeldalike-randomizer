extends "res://tests/assertions.gd"
## Headless tests for the Dungeon 3 logic model and vanilla beatability.


func test_layout_has_twenty_two_rooms_and_every_check_is_shuffleable() -> void:
	assert_eq(Dungeon3Logic.ROOMS.size(), 22, "22 rooms")
	assert_eq(Dungeon3Logic.placeable_check_ids().size(), 18, "17 checks plus the boss reward are shuffleable")
	assert_true(Dungeon3Logic.check_by_id("d3_miniboss_galeleaf_fan").get("placeable", false), "mini-boss chest shuffles")
	assert_true(Dungeon3Logic.check_by_id(Dungeon3Logic.BOSS_REWARD_CHECK).get("placeable", false), "boss reward shuffles")


func test_vanilla_placement_is_beatable() -> void:
	var result := Dungeon3Validator.validate(Dungeon3Logic.vanilla_placement())
	assert_true(result["beatable"], "vanilla placement is beatable")
	assert_true(result["errors"].is_empty(), "vanilla placement has no adapter errors")
	assert_true(result["reachable_rooms"].has("d3_boss_room"), "vanilla search enters the boss room")
	assert_true(result["reachable_checks"].has("d3_miniboss_galeleaf_fan"), "vanilla Galeleaf Fan is reachable")
	assert_true(result["reachable_checks"].has("d3_bosskey_boss_key"), "vanilla Boss Key is reachable")
	assert_true(result["reachable_checks"].has("d3_sail_key3"), "vanilla Key 3 is reachable")
	assert_true(result["reachable_rooms"].has("d3_boss_key_loft"), "Lock 2 can be opened")
	assert_true(result["reachable_rooms"].has("d3_switch_terrace"), "Lock 3 can be opened")


func test_vanilla_c2_checks_stay_closed_without_their_items() -> void:
	var result := Dungeon3Validator.validate(Dungeon3Logic.vanilla_placement())
	for check_id in Dungeon3Logic.C2_CHECKS:
		assert_true(result["unreachable_checks"].has(check_id), "vanilla %s needs its other item" % check_id)


func test_later_items_open_c2_checks() -> void:
	var result := Dungeon3Validator.validate(
		Dungeon3Logic.vanilla_placement(),
		{"starting_items": [
			Dungeon3Logic.ITEM_EMBERSEED,
			Dungeon3Logic.ITEM_VINE_WHIP,
			Dungeon3Logic.ITEM_TIDE_PEARL,
			Dungeon3Logic.ITEM_THORNBLOOM_BOW,
		]}
	)
	assert_true(result["beatable"], "vanilla stays beatable with later items")
	assert_true(result["unreachable_checks"].is_empty(), "later items open every Dungeon 3 check")


func test_boss_needs_fan_switches_and_boss_key() -> void:
	var no_fan := Dungeon3Logic.vanilla_placement()
	no_fan["d3_miniboss_galeleaf_fan"] = Dungeon3Logic.ITEM_FILLER
	var blocked := Dungeon3Validator.validate(no_fan)
	assert_false(blocked["reachable_rooms"].has("d3_boss_room"), "boss room stays shut without the Galeleaf Fan")
