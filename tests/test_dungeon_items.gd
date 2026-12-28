extends "res://tests/assertions.gd"
## game.gd keeps maps, wayfinders, boss keys, and small keys per dungeon.

const Helpers := preload("res://tests/helpers.gd")


func test_empty_dungeon_id_uses_the_current_dungeon() -> void:
	Game.current_dungeon_id = "dungeon_2"
	assert_eq(Game.resolve_dungeon_id(""), "dungeon_2")
	assert_eq(Game.resolve_dungeon_id("dungeon_1"), "dungeon_1")
	Game.add_small_key()
	assert_eq(Game.get_small_keys("dungeon_2"), 1)
	assert_eq(Game.get_small_keys("dungeon_1"), 0)


func test_maps_wayfinders_and_boss_keys_are_per_dungeon() -> void:
	Game.grant_dungeon_map("dungeon_1")
	Game.grant_wayfinder("dungeon_1")
	Game.grant_boss_key("dungeon_1")
	assert_true(Game.has_dungeon_map("dungeon_1"))
	assert_true(Game.has_wayfinder("dungeon_1"))
	assert_true(Game.has_boss_key("dungeon_1"))
	assert_false(Game.has_dungeon_map("dungeon_2"))
	assert_false(Game.has_wayfinder("dungeon_2"))
	assert_false(Game.has_boss_key("dungeon_2"))
	Game.current_dungeon_id = "dungeon_2"
	assert_false(Game.has_dungeon_map(), "default lookup follows the current dungeon")
	assert_false(Game.has_boss_key())
	Game.grant_dungeon_map()
	assert_true(Game.has_dungeon_map("dungeon_2"))
	assert_true(Game.has_dungeon_map("dungeon_1"), "dungeon 1 map is still owned")


func test_collect_item_applies_dungeon_item_flags() -> void:
	var key := load("res://items/small_key.tres") as ItemData
	var map := load("res://items/dungeon_map.tres") as ItemData
	var wayfinder := load("res://items/wayfinder.tres") as ItemData
	var boss_key := load("res://items/boss_key.tres") as ItemData
	Game.collect_item(key)
	Game.collect_item(map)
	Game.collect_item(wayfinder)
	Game.collect_item(boss_key)
	assert_eq(Game.get_small_keys("dungeon_1"), 1)
	assert_true(Game.has_dungeon_map("dungeon_1"))
	assert_true(Game.has_wayfinder("dungeon_1"))
	assert_true(Game.has_boss_key("dungeon_1"))
	assert_true(Game.has_item(map))
	assert_true(Game.has_item(boss_key))
	Game.collect_item(key)
	assert_eq(Game.get_small_keys("dungeon_1"), 2, "each small-key pickup adds one")
	Game.collect_item(boss_key)
	assert_true(Game.has_boss_key("dungeon_1"), "boss key is not consumed by a second pickup")


func test_collect_item_without_dungeon_id_uses_current_dungeon() -> void:
	Game.current_dungeon_id = "dungeon_2"
	var key := ItemData.new()
	key.item_name = "Small Key"
	key.equippable = false
	key.is_small_key = true
	key.dungeon_id = ""
	Game.collect_item(key)
	assert_eq(Game.get_small_keys("dungeon_2"), 1)
	assert_eq(Game.get_small_keys("dungeon_1"), 0)


func test_boss_key_requirement_is_checked_per_dungeon() -> void:
	var boss_key := load("res://items/boss_key.tres") as ItemData
	assert_false(Game.meets_requirement(boss_key))
	Game.grant_boss_key("dungeon_1")
	assert_true(Game.meets_requirement(boss_key, "dungeon_1"))
	assert_false(Game.meets_requirement(boss_key, "dungeon_2"))
	assert_true(Game.meets_requirement(null), "a door with no required item is open")


func test_entering_a_room_sets_the_current_dungeon() -> void:
	Game.current_dungeon_id = "dungeon_2"
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_entrance.tscn")
	assert_not_null(scene)
	assert_eq(Game.current_dungeon_id, "dungeon_1")
	assert_true(Game.is_room_visited("d1_entrance"))
	assert_eq(Game.current_room_id, "d1_entrance")
