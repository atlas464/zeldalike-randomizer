extends "res://tests/assertions.gd"
## Debug catalog discovery, warps, item grants, and the debug-flag gate.

const Helpers := preload("res://tests/helpers.gd")


func test_room_discovery_lists_dungeon_rooms_and_overworld() -> void:
	var rooms := DebugCatalog.discover_rooms()
	assert_true(rooms.size() >= 48, "expected dungeon rooms plus the overworld")
	var paths: Dictionary = {}
	var groups: Dictionary = {}
	for room in rooms:
		paths[str(room.get("path", ""))] = room
		groups[str(room.get("group", ""))] = true
	assert_true(paths.has("res://overworld.tscn"), "overworld is a warp target")
	assert_true(paths.has("res://rooms/d1_entrance.tscn"), "Dungeon 1 entrance is discovered")
	assert_true(paths.has("res://rooms/d2_entrance.tscn"), "Dungeon 2 entrance is discovered")
	assert_true(paths.has("res://rooms/d3_entrance.tscn"), "Dungeon 3 entrance is discovered")
	assert_eq(str(paths["res://overworld.tscn"].get("group", "")), "overworld")
	assert_eq(str(paths["res://rooms/d1_entrance.tscn"].get("dungeon_id", "")), "dungeon_1")
	assert_eq(str(paths["res://rooms/d2_entrance.tscn"].get("dungeon_id", "")), "dungeon_2")
	assert_eq(str(paths["res://rooms/d3_entrance.tscn"].get("dungeon_id", "")), "dungeon_3")
	assert_true(groups.has("overworld"))
	assert_true(groups.has("dungeon_1"))
	assert_true(groups.has("dungeon_2"))
	assert_true(groups.has("dungeon_3"))
	var d1_spawns: PackedStringArray = paths["res://rooms/d1_entrance.tscn"].get("spawns", PackedStringArray())
	assert_true(d1_spawns.has("FromSouth"), "Dungeon 1 entrance exposes FromSouth")
	var listed := DebugCatalog.room_scene_paths()
	var dir := DirAccess.open("res://rooms")
	assert_not_null(dir, "rooms/ is missing")
	if dir != null:
		dir.list_dir_begin()
		var name := dir.get_next()
		while name != "":
			if not dir.current_is_dir() and name.ends_with(".tscn"):
				assert_true(listed.has("res://rooms/%s" % name), "discovery missed %s" % name)
			name = dir.get_next()
		dir.list_dir_end()


func test_warp_lands_in_the_right_scene_with_dungeon_id() -> void:
	var overworld: Node = await Helpers.load_scene(tree, "res://overworld.tscn")
	assert_not_null(overworld)
	var tools := tree.root.get_node("DebugTools")
	assert_true(tools.warp_to("res://rooms/d2_entrance.tscn", "FromSouth"))
	await Helpers.wait_frames(tree, 4)
	var scene := tree.current_scene
	assert_not_null(scene)
	assert_eq(scene.scene_file_path, "res://rooms/d2_entrance.tscn")
	assert_eq(Game.current_dungeon_id, "dungeon_2")
	assert_eq(Game.current_room_id, "d2_entrance")
	assert_true(tools.warp_to("res://rooms/d1_boss_room.tscn", "FromSouth"))
	await Helpers.wait_frames(tree, 4)
	scene = tree.current_scene
	assert_not_null(scene)
	assert_eq(scene.scene_file_path, "res://rooms/d1_boss_room.tscn")
	assert_eq(Game.current_dungeon_id, "dungeon_1")
	assert_eq(Game.current_room_id, "d1_boss_room")
	assert_true(tools.warp_to("res://overworld.tscn", "FromCave"))
	await Helpers.wait_frames(tree, 4)
	scene = tree.current_scene
	assert_not_null(scene)
	assert_eq(scene.scene_file_path, "res://overworld.tscn")


func test_item_grants_change_game_state() -> void:
	var items := DebugCatalog.load_items()
	assert_true(items.size() >= 1, "item table should not be empty")
	var granted: ItemData = null
	for item in items:
		if item.equippable:
			granted = item
			break
	assert_not_null(granted, "expected an equippable item-table entry")
	if granted == null:
		return
	assert_false(Game.has_item(granted))
	var tools := tree.root.get_node("DebugTools")
	tools.grant_item(granted)
	assert_true(Game.has_item(granted), "granting an item-table entry records ownership")
	tools.revoke_item(granted)
	assert_false(Game.has_item(granted), "revoking an item-table entry clears ownership")

	var key: ItemData = null
	var dungeon_map: ItemData = null
	var wayfinder: ItemData = null
	var boss_key: ItemData = null
	for item in items:
		if item.is_small_key and key == null:
			key = item
		elif item.is_dungeon_map and dungeon_map == null:
			dungeon_map = item
		elif item.is_wayfinder and wayfinder == null:
			wayfinder = item
		elif item.is_boss_key and boss_key == null:
			boss_key = item
	assert_not_null(key, "item table has a small key")
	assert_not_null(dungeon_map, "item table has a dungeon map")
	assert_not_null(wayfinder, "item table has a wayfinder")
	assert_not_null(boss_key, "item table has a boss key")
	if key != null:
		tools.grant_item(key)
		assert_eq(Game.get_small_keys(key.dungeon_id), 1)
		DebugCatalog.set_small_keys(key.dungeon_id, 3)
		assert_eq(Game.get_small_keys(key.dungeon_id), 3)
	if dungeon_map != null:
		tools.grant_item(dungeon_map)
		assert_true(Game.has_dungeon_map(dungeon_map.dungeon_id))
		tools.revoke_item(dungeon_map)
		assert_false(Game.has_dungeon_map(dungeon_map.dungeon_id))
	if wayfinder != null:
		tools.grant_item(wayfinder)
		assert_true(Game.has_wayfinder(wayfinder.dungeon_id))
	if boss_key != null:
		tools.grant_item(boss_key)
		assert_true(Game.has_boss_key(boss_key.dungeon_id))
	DebugCatalog.set_max_health(10)
	assert_eq(Game.player_max_health, 10)
	Game.player_health = 2
	DebugCatalog.refill_health()
	assert_eq(Game.player_health, Game.player_max_health)
	DebugCatalog.set_currency(40)
	assert_eq(Game.currency, 40)
	Game.canopy_switch_pulled = true
	assert_true(Game.has_flag("d2_canopy_switch"))
	Game.switch_smashed = true
	assert_true(Game.switch_smashed)


func test_debug_menu_is_disabled_when_the_flag_is_off() -> void:
	var tools := tree.root.get_node("DebugTools")
	DebugFlags.set_override(false)
	assert_false(DebugFlags.enabled())
	assert_false(tools.is_enabled())
	assert_false(tools.try_toggle())
	assert_false(tools.is_open())
	assert_false(tools.warp_to("res://rooms/d1_entrance.tscn"))
	var items := DebugCatalog.load_items()
	var granted: ItemData = null
	for item in items:
		if item.equippable:
			granted = item
			break
	if granted != null:
		tools.grant_item(granted)
		assert_false(Game.has_item(granted), "grants do nothing while the flag is off")
	DebugFlags.set_override(true)
	assert_true(DebugFlags.enabled())
	assert_true(tools.try_toggle())
	assert_true(tools.is_open())
	tools.try_toggle()
	assert_false(tools.is_open())
	DebugFlags.clear_override()
