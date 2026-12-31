extends "res://tests/assertions.gd"
## Save-and-reload round trip, missing and corrupt slots, and reserved
## randomizer / overworld fields. Uses user://test_saves so real slots stay
## untouched. Picked up by tests/run_tests.gd as a test_*.gd suite.

const Helpers := preload("res://tests/helpers.gd")
const TEST_DIR := "user://test_saves"


func test_save_and_reload_round_trip() -> void:
	_prepare()
	# capture_save() snapshots the live Player when one is in the current scene.
	# Put the bow and the stored position on that hero so the round trip matches
	# a real save. Continue still does not restore this position.
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_west_key.tscn")
	assert_not_null(scene, "west key room loads for the save round trip")
	var player := scene.get_node_or_null("Player") as Player if scene != null else null
	assert_not_null(player, "west key room has a Player")
	var bow := load("res://items/bow.tres") as ItemData
	if player != null:
		player.item_slot = bow
		player.global_position = Vector2(960.0, 720.0)
	Game.save_seed = 42
	Game.shuffle_mode = "local_keys"
	Game.current_scene_path = "res://rooms/d1_west_key.tscn"
	Game.current_room_id = "d1_west_key"
	Game.current_dungeon_id = "dungeon_1"
	Game.equipped_path = "res://items/bow.tres"
	Game.collected_paths = PackedStringArray(["res://items/bow.tres", "res://items/emberseed.tres"])
	Game.owned_paths = {"res://items/dungeon_map.tres@dungeon_1": true}
	Game.switch_smashed = true
	Game.small_keys_by_dungeon = {"dungeon_1": 2, "dungeon_2": 1}
	Game.dungeon_maps = {"dungeon_1": true}
	Game.wayfinders = {"dungeon_1": true}
	Game.boss_keys = {"dungeon_1": true}
	Game.unlocked_doors = {"d1_lock_1": true, "d1_lock_2": true}
	Game.opened_chests = {"d1_west_key_chest": true, "d1_hub_chest": true}
	Game.room_flags = {"d1_vine_west_key": true}
	Game.visited_rooms = {"d1_entrance": true, "d1_west_key": true}
	Game.player_max_health = 8
	Game.player_health = 5
	Game.currency = 37
	Game._defeated = {"res://rooms/d1_west_key.tscn#Enemy": true}
	Game.overworld_screen = "D4"
	Game.player_x = 960.0
	Game.player_y = 720.0

	assert_true(Game.save_slot(0), "save slot 0")
	var before: Dictionary = Game.capture_save()

	Game.reset_run()
	assert_eq(Game.equipped_path, "", "reset clears equipment")
	assert_eq(Game.player_health, 6, "reset restores health")
	assert_eq(Game.currency, 0, "reset clears currency")

	assert_true(Game.load_slot(0), "load slot 0")
	assert_eq(Game.save_seed, 42, "seed")
	assert_eq(Game.shuffle_mode, "local_keys", "shuffle_mode")
	assert_eq(Game.current_scene_path, "res://rooms/d1_west_key.tscn", "scene_path")
	assert_eq(Game.current_room_id, "d1_west_key", "current_room_id")
	assert_eq(Game.equipped_path, "res://items/bow.tres", "equipped_path")
	assert_true(Game.collected_paths.has("res://items/bow.tres"), "collected bow")
	assert_true(Game.collected_paths.has("res://items/emberseed.tres"), "collected emberseed")
	assert_true(Game.owned_paths.has("res://items/dungeon_map.tres@dungeon_1"), "owned map")
	assert_true(Game.switch_smashed, "switch_smashed")
	assert_eq(Game.get_small_keys("dungeon_1"), 2, "dungeon 1 keys")
	assert_eq(Game.get_small_keys("dungeon_2"), 1, "dungeon 2 keys")
	assert_true(Game.has_dungeon_map("dungeon_1"), "dungeon map")
	assert_true(Game.has_wayfinder("dungeon_1"), "wayfinder")
	assert_true(Game.has_boss_key("dungeon_1"), "boss key")
	assert_true(Game.is_door_unlocked("d1_lock_1"), "lock 1")
	assert_true(Game.is_door_unlocked("d1_lock_2"), "lock 2")
	assert_true(Game.is_chest_opened("d1_west_key_chest"), "west key chest")
	assert_true(Game.is_chest_opened("d1_hub_chest"), "hub chest")
	assert_true(Game.has_flag("d1_vine_west_key"), "room flag")
	assert_true(Game.is_room_visited("d1_entrance"), "visited entrance")
	assert_true(Game.is_room_visited("d1_west_key"), "visited west key room")
	assert_eq(Game.player_max_health, 8, "max health")
	assert_eq(Game.player_health, 5, "health")
	assert_eq(Game.currency, 37, "currency")
	assert_true(Game._defeated.has("res://rooms/d1_west_key.tscn#Enemy"), "defeated enemy")
	assert_eq(Game.overworld_screen, "D4", "overworld screen")
	assert_true(is_equal_approx(Game.player_x, 960.0), "player_x")
	assert_true(is_equal_approx(Game.player_y, 720.0), "player_y")

	var after: Dictionary = Game.capture_save()
	for key in ["seed", "shuffle_mode", "scene_path", "current_room_id", "equipped_path", "player_health", "player_max_health", "currency", "switch_smashed"]:
		assert_eq(str(before[key]), str(after[key]), "field %s" % key)
	_cleanup()


func test_missing_slot_is_safe() -> void:
	_prepare()
	var result: Dictionary = Game.saves().read_slot(2)
	assert_eq(int(result["status"]), SaveData.Status.MISSING, "missing status")
	assert_false(Game.load_slot(2), "missing load returns false")
	_cleanup()


func test_corrupt_slot_is_safe() -> void:
	_prepare()
	_write_raw(1, "{ this is not json")
	var result: Dictionary = Game.saves().read_slot(1)
	assert_eq(int(result["status"]), SaveData.Status.CORRUPT, "corrupt json status")
	assert_false(Game.load_slot(1), "corrupt json load returns false")
	_cleanup()


func test_empty_file_is_corrupt() -> void:
	_prepare()
	_write_raw(1, "")
	var result: Dictionary = Game.saves().read_slot(1)
	assert_eq(int(result["status"]), SaveData.Status.CORRUPT, "empty file status")
	_cleanup()


func test_wrong_types_are_corrupt() -> void:
	_prepare()
	_write_raw(1, JSON.stringify({"version": 1, "collected_paths": 12, "player_health": 4}))
	var result: Dictionary = Game.saves().read_slot(1)
	assert_eq(int(result["status"]), SaveData.Status.CORRUPT, "collected_paths type")
	_write_raw(1, JSON.stringify({"version": 99, "player_health": 4}))
	result = Game.saves().read_slot(1)
	assert_eq(int(result["status"]), SaveData.Status.CORRUPT, "future version")
	_write_raw(1, JSON.stringify({"player_health": 4}))
	result = Game.saves().read_slot(1)
	assert_eq(int(result["status"]), SaveData.Status.CORRUPT, "no version")
	_cleanup()


func test_future_fields_seed_and_overworld_are_kept() -> void:
	_prepare()
	var record: Dictionary = Game.saves().empty_record()
	record["seed"] = 7
	record["shuffle_mode"] = "global"
	record["saved_at"] = 100
	record["future_randomizer_table"] = {"chest": "bow"}
	record["overworld_screen"] = "D4"
	record["player_x"] = 960.0
	record["player_y"] = 720.0
	record["scene_path"] = "res://overworld.tscn"
	_write_raw(1, JSON.stringify(record))
	var result: Dictionary = Game.saves().read_slot(1)
	assert_eq(int(result["status"]), SaveData.Status.OK, "future fields still readable")
	assert_eq(int(result["data"]["seed"]), 7, "seed kept")
	assert_eq(str(result["data"]["shuffle_mode"]), "global", "shuffle kept")
	assert_true(result["data"].has("extras"), "extras bag")
	assert_true((result["data"]["extras"] as Dictionary).has("future_randomizer_table"), "unknown key kept")
	assert_eq(str(result["data"]["overworld_screen"]), "D4", "overworld screen id")
	assert_true(is_equal_approx(float(result["data"]["player_x"]), 960.0), "player_x kept")
	assert_eq(str(result["data"]["scene_path"]), "res://overworld.tscn", "scene path")
	_cleanup()


func test_corrupt_load_does_not_clobber_run() -> void:
	_prepare()
	Game.currency = 55
	Game.player_health = 3
	_write_raw(1, "<<<<")
	assert_false(Game.load_slot(1), "corrupt load fails")
	assert_eq(Game.currency, 55, "currency kept")
	assert_eq(Game.player_health, 3, "health kept")
	_cleanup()


func test_slots_are_independent() -> void:
	_prepare()
	Game.currency = 10
	assert_true(Game.save_slot(0), "save slot 0")
	Game.currency = 20
	assert_true(Game.save_slot(2), "save slot 2")
	Game.reset_run()
	assert_true(Game.load_slot(0), "load slot 0")
	assert_eq(Game.currency, 10, "slot 0 currency")
	assert_true(Game.load_slot(2), "load slot 2")
	assert_eq(Game.currency, 20, "slot 2 currency")
	assert_eq(Game.continue_slot(), 2, "continue uses last slot")
	_cleanup()


func test_continue_starts_at_overworld_center() -> void:
	_prepare()
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_west_key.tscn")
	assert_not_null(scene, "west key room loads before continue")
	var player := scene.get_node_or_null("Player") as Player if scene != null else null
	assert_not_null(player, "west key room has a Player")
	if player != null:
		player.global_position = Vector2(288.0, 432.0)
	Game.current_scene_path = "res://rooms/d1_west_key.tscn"
	Game.current_room_id = "d1_west_key"
	Game.player_x = 288.0
	Game.player_y = 432.0
	Game.currency = 19
	assert_true(Game.save_slot(0), "save dungeon state")

	var saved: Dictionary = Game.saves().read_slot(0)
	assert_eq(int(saved["status"]), SaveData.Status.OK, "saved slot is readable")
	assert_eq(str(saved["data"]["scene_path"]), "res://rooms/d1_west_key.tscn", "save keeps scene_path")
	assert_true(is_equal_approx(float(saved["data"]["player_x"]), 288.0), "save keeps player_x")
	assert_true(is_equal_approx(float(saved["data"]["player_y"]), 432.0), "save keeps player_y")

	Game.reset_run()
	var path := Game.begin_load_game(0)
	assert_eq(path, Game.START_SCENE, "continue starts on the overworld")
	assert_eq(Game.currency, 19, "continue restores run state")
	assert_eq(Game.overworld_screen, "D4", "continue uses the center overworld screen")

	var overworld: Node = await Helpers.load_scene(tree, path)
	assert_not_null(overworld, "overworld loads after continue")
	var hero := overworld.get_node_or_null("Player") as Player if overworld != null else null
	assert_not_null(hero, "overworld has a Player")
	if hero != null:
		assert_true(is_equal_approx(hero.global_position.x, 960.0), "continue uses the default spawn x")
		assert_true(is_equal_approx(hero.global_position.y, 540.0), "continue uses the default spawn y")
	_cleanup()


func test_canopy_switch_saves_and_restores() -> void:
	_prepare()
	Game.canopy_switch_pulled = true
	assert_true(Game.save_slot(0), "canopy switch save writes")
	Game.reset_run()
	assert_false(Game.canopy_switch_pulled, "reset clears the Canopy Switch")
	assert_true(Game.load_slot(0), "canopy switch save loads")
	assert_true(Game.canopy_switch_pulled, "Canopy Switch stays pulled after load")
	_cleanup()


func test_upper_vane_saves_and_restores() -> void:
	_prepare()
	Game.vane_wheel_spun = true
	assert_true(Game.save_slot(0), "upper vane save writes")
	Game.reset_run()
	assert_false(Game.vane_wheel_spun, "reset clears the Upper Vane Switch")
	assert_true(Game.load_slot(0), "upper vane save loads")
	assert_true(Game.vane_wheel_spun, "Upper Vane Switch stays spun after load")
	_cleanup()


func _prepare() -> void:
	_wipe_test_dir()
	Game.autosave_enabled = false
	Game.use_save_dir(TEST_DIR)
	Game.reset_run()
	Game.current_slot = -1
	Helpers.dismiss_overlay()


func _cleanup() -> void:
	_wipe_test_dir()
	Game.use_save_dir(SaveData.SAVE_DIR)
	Game.autosave_enabled = true
	Game.current_slot = -1
	Game.reset_run()


func _write_raw(slot: int, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_DIR))
	var file := FileAccess.open(Game.saves().slot_path(slot), FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _wipe_test_dir() -> void:
	var abs_dir := ProjectSettings.globalize_path(TEST_DIR)
	if not DirAccess.dir_exists_absolute(abs_dir):
		return
	var dir := DirAccess.open(TEST_DIR)
	if dir == null:
		return
	dir.list_dir_begin()
	var name := dir.get_next()
	while name != "":
		if not dir.current_is_dir():
			dir.remove(name)
		name = dir.get_next()
	dir.list_dir_end()
