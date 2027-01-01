extends "res://tests/assertions.gd"
## Small keys are spent once. The door they open stays open for the run.

const Helpers := preload("res://tests/helpers.gd")


func test_spend_small_key_requires_a_held_key() -> void:
	assert_eq(Game.get_small_keys(), 0, "fresh run starts with no keys")
	assert_false(Game.spend_small_key(), "spending with none held fails")
	assert_eq(Game.get_small_keys(), 0, "failed spend leaves the count at 0")
	Game.add_small_key()
	assert_eq(Game.get_small_keys(), 1)
	assert_true(Game.spend_small_key(), "spending a held key succeeds")
	assert_eq(Game.get_small_keys(), 0)
	assert_false(Game.spend_small_key(), "a spent key cannot be spent again")


func test_keys_are_kept_per_dungeon() -> void:
	Game.add_small_key("dungeon_1", 2)
	Game.add_small_key("dungeon_2", 1)
	assert_true(Game.spend_small_key("dungeon_1"))
	assert_eq(Game.get_small_keys("dungeon_1"), 1)
	assert_eq(Game.get_small_keys("dungeon_2"), 1, "dungeon 2 keys are untouched")
	assert_false(Game.spend_small_key("dungeon_3"))
	assert_eq(Game.get_small_keys("dungeon_2"), 1)


func test_locked_door_stays_shut_without_a_key() -> void:
	var door: Door = await Helpers.spawn_door(tree, "test_lock_empty")
	var player: Player = await Helpers.spawn_player(tree)
	assert_true(door.is_key_locked())
	door._on_sense_body_entered(player)
	assert_true(door.is_key_locked(), "door stays locked with no key")
	assert_false(Game.is_door_unlocked("test_lock_empty"))
	assert_eq(Game.get_small_keys(), 0)
	Helpers.free_node(door)
	Helpers.free_node(player)


func test_touching_locked_door_spends_one_key_and_unlocks() -> void:
	Game.add_small_key("dungeon_1", 2)
	var door: Door = await Helpers.spawn_door(tree, "test_lock_spend")
	var player: Player = await Helpers.spawn_player(tree)
	door._on_sense_body_entered(player)
	assert_eq(Game.get_small_keys(), 1, "one key is spent")
	assert_true(Game.is_door_unlocked("test_lock_spend"))
	assert_false(door.is_key_locked())
	door._on_sense_body_entered(player)
	assert_eq(Game.get_small_keys(), 1, "an open door does not spend another key")
	Helpers.free_node(door)
	Helpers.free_node(player)


func test_unlocked_door_stays_open_after_reload() -> void:
	Game.add_small_key()
	var door: Door = await Helpers.spawn_door(tree, "test_lock_persist")
	var player: Player = await Helpers.spawn_player(tree)
	door._on_sense_body_entered(player)
	assert_true(Game.is_door_unlocked("test_lock_persist"))
	Helpers.free_node(door)
	await Helpers.wait_frames(tree)
	var again: Door = await Helpers.spawn_door(tree, "test_lock_persist")
	assert_false(again.is_key_locked(), "reloaded door remembers the unlock")
	assert_eq(Game.get_small_keys(), 0, "reload does not refund the key")
	Helpers.free_node(again)
	Helpers.free_node(player)


func test_paired_door_unlocks_with_its_partner() -> void:
	Game.add_small_key()
	var door: Door = await Helpers.spawn_door(tree, "test_lock_a")
	door.paired_door_id = "test_lock_b"
	var player: Player = await Helpers.spawn_player(tree)
	door._on_sense_body_entered(player)
	assert_true(Game.is_door_unlocked("test_lock_a"))
	assert_true(Game.is_door_unlocked("test_lock_b"), "the far side unlocks too")
	Helpers.free_node(door)
	Helpers.free_node(player)


func test_hub_lock_opens_and_stays_open() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_central_hub.tscn")
	assert_not_null(scene, "central hub loads")
	var door := scene.get_node("DoorEast") as Door
	var player := scene.get_node("Player") as Player
	assert_true(door.is_key_locked(), "Lock 1 starts shut")
	door._on_sense_body_entered(player)
	await Helpers.wait_frames(tree)
	assert_eq(tree.current_scene.scene_file_path, "res://rooms/d1_central_hub.tscn", "no key, no passage")
	Game.add_small_key()
	await Helpers.stand_in_doorway(tree, player, door)
	door._on_sense_body_entered(player)
	await Helpers.wait_seconds(tree, 0.4)
	Helpers.release_door_push()
	assert_eq(Game.get_small_keys(), 0)
	assert_true(Game.is_door_unlocked("d1_lock_1"))
	assert_eq(tree.current_scene.scene_file_path, "res://rooms/d1_east_entry.tscn")
	scene = await Helpers.load_scene(tree, "res://rooms/d1_central_hub.tscn")
	door = scene.get_node("DoorEast") as Door
	assert_false(door.is_key_locked(), "Lock 1 stays open on return")


func test_east_channel_lock_2_spends_a_key_and_stays_open() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_east_channel.tscn")
	assert_not_null(scene, "east channel loads")
	var door := scene.get_node("DoorWest") as Door
	var player := scene.get_node("Player") as Player
	assert_eq(door.door_id, "d1_lock_2")
	assert_true(door.is_key_locked(), "Lock 2 starts shut")
	door._on_sense_body_entered(player)
	await Helpers.wait_frames(tree)
	assert_eq(tree.current_scene.scene_file_path, "res://rooms/d1_east_channel.tscn", "no key, no passage")
	Game.add_small_key()
	await Helpers.stand_in_doorway(tree, player, door)
	door._on_sense_body_entered(player)
	await Helpers.wait_seconds(tree, 0.4)
	Helpers.release_door_push()
	assert_eq(Game.get_small_keys(), 0)
	assert_true(Game.is_door_unlocked("d1_lock_2"))
	assert_eq(tree.current_scene.scene_file_path, "res://rooms/d1_boss_key.tscn")
	scene = await Helpers.load_scene(tree, "res://rooms/d1_east_channel.tscn")
	door = scene.get_node("DoorWest") as Door
	assert_false(door.is_key_locked(), "Lock 2 stays open on return")


func test_boss_door_needs_the_dungeon_boss_key() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_boss_antechamber.tscn")
	assert_not_null(scene)
	var door := scene.get_node("DoorEast") as Door
	var player := scene.get_node("Player") as Player
	assert_not_null(door.required_item)
	assert_true(door.required_item.is_boss_key)
	assert_false(Game.meets_requirement(door.required_item, door.dungeon_id))
	door._on_sense_body_entered(player)
	await Helpers.wait_frames(tree)
	assert_eq(tree.current_scene.scene_file_path, "res://rooms/d1_boss_antechamber.tscn", "Boss Door stays shut without the Boss Key")
	Game.grant_boss_key("dungeon_1")
	assert_true(Game.meets_requirement(door.required_item, door.dungeon_id))
	door._on_sense_body_entered(player)
	await Helpers.wait_frames(tree, 3)
	assert_eq(tree.current_scene.scene_file_path, "res://rooms/d1_boss_room.tscn")

