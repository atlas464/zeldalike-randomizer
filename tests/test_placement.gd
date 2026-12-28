extends "res://tests/assertions.gd"
## Placement table lookup, scene fallback, and vanilla room contents.
## Fits the headless runner in tests/run_tests.gd.

const Helpers := preload("res://tests/helpers.gd")


func test_vanilla_table_matches_room_scenes() -> void:
	Game.load_vanilla_placements()
	var problems := PlacementVerify.vanilla_mismatches()
	assert_true(problems.is_empty(), "vanilla table matches scene exports: %s" % ", ".join(problems))
	var table := Game.placement_table
	assert_not_null(table, "Game loaded a placement table")
	if table == null:
		return
	assert_true(table.has_check("d1_guard_key1"), "table lists d1_guard_key1")
	assert_true(table.has_check("d1_miniboss_emberseed"), "table lists d1_miniboss_emberseed")
	assert_true(table.has_check("d1_boss_heart"), "table lists the boss reward check")
	assert_eq(table.check_ids().size(), 27, "table has the current seed-zero checks")
	assert_true(table.has_check("d2_guard_key1"), "table lists d2_guard_key1")
	assert_true(table.has_check("d2_miniboss_vine_whip"), "table lists d2_miniboss_vine_whip")
	assert_true(table.has_check("d2_boss_heart"), "table lists the Dungeon 2 boss reward")
	for check_id in table.check_ids():
		var placed := table.item_for(check_id)
		assert_true(
			placed != null and placed.resource_path.begins_with("res://items/"),
			"%s points at an item-table entry" % check_id
		)


func test_room_chests_read_from_table() -> void:
	Game.load_vanilla_placements()
	var problems := PlacementVerify.runtime_mismatches()
	assert_true(problems.is_empty(), "room chests read table contents: %s" % ", ".join(problems))


func test_table_overrides_scene_item() -> void:
	var table := PlacementTable.new()
	table.placements = {
		"d1_guard_key1": load("res://items/emberseed.tres"),
	}
	Game.set_placement_table(table)
	var room: Node = await Helpers.load_scene(tree, "res://rooms/d1_guard_room.tscn")
	assert_not_null(room)
	var chest := _chest_with_id(room, "d1_guard_key1")
	assert_not_null(chest, "guard room has d1_guard_key1")
	if chest != null:
		assert_true(
			Game.same_item(chest.item, load("res://items/emberseed.tres") as ItemData),
			"table entry replaces the scene item"
		)
	Game.load_vanilla_placements()


func test_missing_entry_falls_back_to_scene_item() -> void:
	var table := PlacementTable.new()
	table.placements = {}
	Game.set_placement_table(table)
	var room: Node = await Helpers.load_scene(tree, "res://rooms/d1_guard_room.tscn")
	assert_not_null(room)
	var chest := _chest_with_id(room, "d1_guard_key1")
	assert_not_null(chest, "guard room chest exists for fallback")
	if chest != null:
		assert_true(
			Game.same_item(chest.item, load("res://items/small_key.tres") as ItemData),
			"missing table entry keeps the scene item"
		)

	var sandbox: Node = await Helpers.load_scene(tree, "res://main.tscn")
	assert_not_null(sandbox)
	var hammer_chest := sandbox.get_node_or_null("Chest") as Chest
	assert_not_null(hammer_chest, "sandbox chest exists")
	if hammer_chest != null:
		assert_true(
			Game.same_item(hammer_chest.item, load("res://items/hammer.tres") as ItemData),
			"chest with no table entry keeps the sandbox hammer"
		)
	Game.load_vanilla_placements()


func test_miniboss_and_boss_rewards_use_table() -> void:
	Game.load_vanilla_placements()
	var miniboss: Node = await Helpers.load_scene(tree, "res://rooms/d1_miniboss.tscn")
	assert_not_null(miniboss)
	var ember_chest := _chest_with_id(miniboss, "d1_miniboss_emberseed")
	assert_not_null(ember_chest, "mini-boss reward chest exists")
	if ember_chest != null:
		assert_true(
			Game.same_item(ember_chest.item, load("res://items/emberseed.tres") as ItemData),
			"mini-boss reward reads its table entry"
		)

	var table := PlacementTable.new()
	table.placements = {
		"d1_miniboss_emberseed": load("res://items/wayfinder.tres"),
		"d1_boss_heart": load("res://items/small_key.tres"),
	}
	Game.set_placement_table(table)
	miniboss = await Helpers.load_scene(tree, "res://rooms/d1_miniboss.tscn")
	ember_chest = _chest_with_id(miniboss, "d1_miniboss_emberseed")
	if ember_chest != null:
		assert_true(
			Game.same_item(ember_chest.item, load("res://items/wayfinder.tres") as ItemData),
			"mini-boss reward follows a shuffled table entry"
		)

	var boss: Node = await Helpers.load_scene(tree, "res://rooms/d1_boss_room.tscn")
	assert_not_null(boss)
	var heart_chest := _chest_with_id(boss, "d1_boss_heart")
	assert_not_null(heart_chest, "boss reward chest exists")
	if heart_chest != null:
		assert_true(
			Game.same_item(heart_chest.item, load("res://items/small_key.tres") as ItemData),
			"boss reward follows a shuffled table entry"
		)
	Game.load_vanilla_placements()


func test_opening_chest_grants_placed_item() -> void:
	var table := PlacementTable.new()
	table.placements = {
		"d1_guard_key1": load("res://items/dungeon_map.tres"),
	}
	Game.set_placement_table(table)
	var room: Node = await Helpers.load_scene(tree, "res://rooms/d1_guard_room.tscn")
	assert_not_null(room)
	var chest := _chest_with_id(room, "d1_guard_key1")
	var player := room.get_node_or_null("Player") as Player if room != null else null
	assert_true(chest != null and player != null, "guard room chest and player exist")
	if chest != null and player != null:
		chest.interact(player)
		Helpers.dismiss_overlay()
		assert_true(Game.has_dungeon_map("dungeon_1"), "opening the chest grants the placed map")
		assert_eq(Game.get_small_keys("dungeon_1"), 0, "opening the chest does not grant the scene key")
		assert_true(Game.is_chest_opened("d1_guard_key1"), "opened state is saved by check id")
	Game.load_vanilla_placements()


func _chest_with_id(room: Node, check_id: String) -> Chest:
	if room == null:
		return null
	for chest in PlacementVerify.chests_in(room):
		if chest.chest_id == check_id:
			return chest
	return null
