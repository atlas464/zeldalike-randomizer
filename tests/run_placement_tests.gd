extends Node
## Headless tests for the placement table, chest lookup, and vanilla fallback.
## Run:
##   godot --headless --path . res://tests/placement_tests.tscn

var _failed: int = 0
var _passed: int = 0


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	_reset_game()
	_test_vanilla_table_matches_scenes()
	_test_dungeon_1_chests_read_from_table()
	_test_table_overrides_scene_item()
	_test_missing_entry_falls_back_to_scene_item()
	_test_miniboss_and_boss_rewards_use_table()
	_test_opening_chest_grants_placed_item()
	print("placement tests: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)


func _reset_game() -> void:
	Game.load_vanilla_placements()
	Game.opened_chests.clear()
	Game.collected_paths = PackedStringArray()
	Game.owned_paths.clear()
	Game.small_keys_by_dungeon.clear()
	Game.dungeon_maps.clear()
	Game.wayfinders.clear()
	Game.boss_keys.clear()
	Game.equipped_path = ""
	Game.player_max_health = 6
	Game.player_health = 6
	Game.currency = 0


func _test_vanilla_table_matches_scenes() -> void:
	var problems := PlacementVerify.vanilla_mismatches()
	_expect(problems.is_empty(), "vanilla table matches scene exports: %s" % ", ".join(problems))
	var table := Game.placement_table
	_expect(table != null, "Game loaded a placement table")
	if table == null:
		return
	_expect(table.has_check("d1_guard_key1"), "table lists d1_guard_key1")
	_expect(table.has_check("d1_miniboss_emberseed"), "table lists d1_miniboss_emberseed")
	_expect(table.has_check("d1_boss_heart"), "table lists the boss reward check")
	_expect(table.check_ids().size() == 11, "table has 10 Dungeon 1 checks plus the boss reward")
	for check_id in table.check_ids():
		var placed := table.item_for(check_id)
		_expect(placed != null and placed.resource_path.begins_with("res://items/"), "%s points at an item-table entry" % check_id)


func _test_dungeon_1_chests_read_from_table() -> void:
	_reset_game()
	var problems := PlacementVerify.runtime_mismatches()
	_expect(problems.is_empty(), "Dungeon 1 chests read table contents: %s" % ", ".join(problems))


func _test_table_overrides_scene_item() -> void:
	_reset_game()
	var table := PlacementTable.new()
	table.placements = {
		"d1_guard_key1": load("res://items/emberseed.tres"),
	}
	Game.set_placement_table(table)
	var room := _add_room("res://rooms/d1_guard_room.tscn")
	var chest := _chest_with_id(room, "d1_guard_key1")
	_expect(chest != null, "guard room has d1_guard_key1")
	if chest != null:
		_expect(
			Game.same_item(chest.item, load("res://items/emberseed.tres") as ItemData),
			"table entry replaces the scene item"
		)
	_free_room(room)
	Game.load_vanilla_placements()


func _test_missing_entry_falls_back_to_scene_item() -> void:
	_reset_game()
	var table := PlacementTable.new()
	table.placements = {}
	Game.set_placement_table(table)
	var room := _add_room("res://rooms/d1_guard_room.tscn")
	var chest := _chest_with_id(room, "d1_guard_key1")
	_expect(chest != null, "guard room chest exists for fallback")
	if chest != null:
		_expect(
			Game.same_item(chest.item, load("res://items/small_key.tres") as ItemData),
			"missing table entry keeps the scene item"
		)
	_free_room(room)

	var sandbox := (load("res://main.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(sandbox)
	var hammer_chest := sandbox.get_node_or_null("Chest") as Chest
	_expect(hammer_chest != null, "sandbox chest exists")
	if hammer_chest != null:
		_expect(
			Game.same_item(hammer_chest.item, load("res://items/hammer.tres") as ItemData),
			"chest with no table entry keeps the sandbox hammer"
		)
	get_tree().root.remove_child(sandbox)
	sandbox.free()
	Game.load_vanilla_placements()


func _test_miniboss_and_boss_rewards_use_table() -> void:
	_reset_game()
	var miniboss := _add_room("res://rooms/d1_miniboss.tscn")
	var ember_chest := _chest_with_id(miniboss, "d1_miniboss_emberseed")
	_expect(ember_chest != null, "mini-boss reward chest exists")
	if ember_chest != null:
		_expect(
			Game.same_item(ember_chest.item, load("res://items/emberseed.tres") as ItemData),
			"mini-boss reward reads Emberseed from the table"
		)
	_free_room(miniboss)

	var table := PlacementTable.new()
	table.placements = {
		"d1_miniboss_emberseed": load("res://items/wayfinder.tres"),
		"d1_boss_heart": load("res://items/small_key.tres"),
	}
	Game.set_placement_table(table)
	miniboss = _add_room("res://rooms/d1_miniboss.tscn")
	ember_chest = _chest_with_id(miniboss, "d1_miniboss_emberseed")
	if ember_chest != null:
		_expect(
			Game.same_item(ember_chest.item, load("res://items/wayfinder.tres") as ItemData),
			"mini-boss reward follows a shuffled table entry"
		)
	_free_room(miniboss)

	var boss := _add_room("res://rooms/d1_boss_room.tscn")
	var heart_chest := _chest_with_id(boss, "d1_boss_heart")
	_expect(heart_chest != null, "boss reward chest exists")
	if heart_chest != null:
		_expect(
			Game.same_item(heart_chest.item, load("res://items/small_key.tres") as ItemData),
			"boss reward follows a shuffled table entry"
		)
	_free_room(boss)
	Game.load_vanilla_placements()


func _test_opening_chest_grants_placed_item() -> void:
	_reset_game()
	var table := PlacementTable.new()
	table.placements = {
		"d1_guard_key1": load("res://items/dungeon_map.tres"),
	}
	Game.set_placement_table(table)
	var room := _add_room("res://rooms/d1_guard_room.tscn")
	var chest := _chest_with_id(room, "d1_guard_key1")
	var player := room.get_node_or_null("Player") as Player
	_expect(chest != null and player != null, "guard room chest and player exist")
	if chest != null and player != null:
		chest.interact(player)
		_dismiss_pickup_box()
		_expect(Game.has_dungeon_map("dungeon_1"), "opening the chest grants the placed map")
		_expect(Game.get_small_keys("dungeon_1") == 0, "opening the chest does not grant the scene key")
		_expect(Game.is_chest_opened("d1_guard_key1"), "opened state is saved by check id")
	_free_room(room)
	Game.load_vanilla_placements()


func _add_room(path: String) -> Node:
	var room := (load(path) as PackedScene).instantiate()
	get_tree().root.add_child(room)
	if not room.is_inside_tree():
		_expect(false, "could not add room %s to the tree" % path)
	return room


func _free_room(room: Node) -> void:
	if room == null:
		return
	if room.get_parent() != null:
		room.get_parent().remove_child(room)
	room.free()


func _chest_with_id(room: Node, check_id: String) -> Chest:
	for chest in PlacementVerify.chests_in(room):
		if chest.chest_id == check_id:
			return chest
	return null


func _dismiss_pickup_box() -> void:
	var overlay := get_tree().root.get_node_or_null("HeldItemOverlay")
	if overlay != null and overlay.has_method("_dismiss"):
		overlay._dismiss()
	get_tree().paused = false


func _expect(ok: bool, message: String) -> void:
	if ok:
		_passed += 1
		print("PASS  %s" % message)
	else:
		_failed += 1
		printerr("FAIL  %s" % message)
