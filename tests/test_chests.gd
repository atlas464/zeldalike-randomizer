extends "res://tests/assertions.gd"
## Chests open once and hand over the item-table entry they hold.
## Opened state is saved by chest_id, matching docs/DUNGEON_1.md.

const Helpers := preload("res://tests/helpers.gd")


func test_chest_gives_its_item_once() -> void:
	var emberseed := load("res://items/emberseed.tres") as ItemData
	var chest: Chest = await Helpers.spawn_chest(tree, "test_chest_emberseed", emberseed)
	var player: Player = await Helpers.spawn_player(tree)
	chest.interact(player)
	Helpers.dismiss_overlay()
	assert_true(chest.is_open)
	assert_true(Game.is_chest_opened("test_chest_emberseed"))
	assert_true(Game.has_item(emberseed), "the Emberseed is collected")
	assert_eq(player.item_slot, emberseed, "empty slot auto-equips the Emberseed")
	chest.interact(player)
	Helpers.dismiss_overlay()
	assert_eq(Game.collected_paths.size(), 1, "a second interact does not grant again")
	Helpers.free_node(chest)
	Helpers.free_node(player)


func test_opened_chest_stays_open_and_gives_nothing() -> void:
	var key := load("res://items/small_key.tres") as ItemData
	var chest: Chest = await Helpers.spawn_chest(tree, "test_chest_key", key)
	var player: Player = await Helpers.spawn_player(tree)
	chest.interact(player)
	Helpers.dismiss_overlay()
	assert_eq(Game.get_small_keys(), 1)
	Helpers.free_node(chest)
	await Helpers.wait_frames(tree)
	var again: Chest = await Helpers.spawn_chest(tree, "test_chest_key", key)
	assert_true(again.is_open, "reloaded chest starts open")
	again.interact(player)
	Helpers.dismiss_overlay()
	assert_eq(Game.get_small_keys(), 1, "an opened chest does not give a second key")
	Helpers.free_node(again)
	Helpers.free_node(player)


func test_guard_room_key_chest_opens_once() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_guard_room.tscn")
	assert_not_null(scene)
	var chest := scene.get_node("ChestKey") as Chest
	var player := scene.get_node("Player") as Player
	assert_eq(chest.chest_id, "d1_guard_key1")
	assert_false(chest.is_open)
	chest.interact(player)
	Helpers.dismiss_overlay()
	assert_true(chest.is_open)
	assert_eq(Game.get_small_keys(), 1, "Key 1 is a small key")
	chest.interact(player)
	Helpers.dismiss_overlay()
	assert_eq(Game.get_small_keys(), 1)
	scene = await Helpers.load_scene(tree, "res://rooms/d1_guard_room.tscn")
	chest = scene.get_node("ChestKey") as Chest
	player = scene.get_node("Player") as Player
	assert_true(chest.is_open, "opened chest stays open after leaving the room")
	chest.interact(player)
	Helpers.dismiss_overlay()
	assert_eq(Game.get_small_keys(), 1)


func test_boss_key_chest_grants_the_dungeon_boss_key() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_boss_key_room.tscn")
	assert_not_null(scene)
	var chest := scene.get_node("ChestBossKey") as Chest
	var player := scene.get_node("Player") as Player
	assert_eq(chest.chest_id, "d1_bosskey_boss_key")
	chest.interact(player)
	Helpers.dismiss_overlay()
	assert_true(Game.has_boss_key("dungeon_1"))
	assert_false(Game.has_boss_key("dungeon_2"))
	chest.interact(player)
	Helpers.dismiss_overlay()
	assert_true(Game.has_boss_key("dungeon_1"))
	scene = await Helpers.load_scene(tree, "res://rooms/d1_boss_key_room.tscn")
	chest = scene.get_node("ChestBossKey") as Chest
	player = scene.get_node("Player") as Player
	assert_true(chest.is_open, "Boss Key chest stays open after leaving")
	chest.interact(player)
	Helpers.dismiss_overlay()
	assert_true(Game.has_boss_key("dungeon_1"))


func test_heart_container_chest_raises_max_health() -> void:
	var heart := load("res://items/heart_container.tres") as ItemData
	var chest: Chest = await Helpers.spawn_chest(tree, "d1_boss_heart", heart)
	var player: Player = await Helpers.spawn_player(tree)
	var before := Game.player_max_health
	chest.interact(player)
	Helpers.dismiss_overlay()
	assert_eq(Game.player_max_health, before + 2)
	chest.interact(player)
	Helpers.dismiss_overlay()
	assert_eq(Game.player_max_health, before + 2, "heart container is granted once")
	Helpers.free_node(chest)
	Helpers.free_node(player)
