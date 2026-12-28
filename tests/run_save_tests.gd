extends SceneTree
## Headless save-and-reload round trip. Run from the project root:
##   godot --headless --path . --script res://tests/run_save_tests.gd
## Uses user://test_saves so real slots are left alone.

const TEST_DIR := "user://test_saves"

var _failed: int = 0
var _passed: int = 0


var _game: Node


func _initialize() -> void:
	_game = root.get_node_or_null("Game")
	if _game == null:
		print("FAIL: Game autoload missing")
		quit(1)
		return
	_wipe_test_dir()
	_game.autosave_enabled = false
	_game.use_save_dir(TEST_DIR)
	_game.reset_run()
	_game.current_slot = -1

	_test_round_trip()
	_test_missing_slot()
	_test_corrupt_slot()
	_test_empty_file()
	_test_wrong_types()
	_test_future_fields_and_seed()
	_test_load_does_not_clobber_on_corrupt()
	_test_slots_are_independent()

	_wipe_test_dir()
	print("save tests: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_round_trip() -> void:
	_game.reset_run()
	_game.save_seed = 42
	_game.shuffle_mode = "local_keys"
	_game.current_scene_path = "res://rooms/d1_guard_room.tscn"
	_game.current_room_id = "d1_guard_room"
	_game.current_dungeon_id = "dungeon_1"
	_game.equipped_path = "res://items/bow.tres"
	_game.collected_paths = PackedStringArray(["res://items/bow.tres", "res://items/emberseed.tres"])
	_game.owned_paths = {"res://items/dungeon_map.tres@dungeon_1": true}
	_game.switch_smashed = true
	_game.small_keys_by_dungeon = {"dungeon_1": 2, "dungeon_2": 1}
	_game.dungeon_maps = {"dungeon_1": true}
	_game.wayfinders = {"dungeon_1": true}
	_game.boss_keys = {"dungeon_1": true}
	_game.unlocked_doors = {"d1_lock_1": true, "d1_lock_2": true}
	_game.opened_chests = {"d1_guard_key1": true, "d1_map_dungeon_map": true}
	_game.room_flags = {"d1_vine_west": true}
	_game.visited_rooms = {"d1_entrance": true, "d1_guard_room": true}
	_game.player_max_health = 8
	_game.player_health = 5
	_game.currency = 37
	_game._defeated = {"res://rooms/d1_guard_room.tscn#Enemy": true}

	_check(_game.save_slot(0), "round trip: save slot 0")
	var before: Dictionary = _game.capture_save()

	_game.reset_run()
	_check(_game.equipped_path == "", "round trip: reset clears equipment")
	_check(_game.player_health == 6, "round trip: reset restores health")
	_check(_game.currency == 0, "round trip: reset clears currency")

	_check(_game.load_slot(0), "round trip: load slot 0")
	_check(_game.save_seed == 42, "round trip: seed")
	_check(_game.shuffle_mode == "local_keys", "round trip: shuffle_mode")
	_check(_game.current_scene_path == "res://rooms/d1_guard_room.tscn", "round trip: scene_path")
	_check(_game.current_room_id == "d1_guard_room", "round trip: current_room_id")
	_check(_game.equipped_path == "res://items/bow.tres", "round trip: equipped_path")
	_check(_game.collected_paths.has("res://items/bow.tres"), "round trip: collected bow")
	_check(_game.collected_paths.has("res://items/emberseed.tres"), "round trip: collected emberseed")
	_check(_game.owned_paths.has("res://items/dungeon_map.tres@dungeon_1"), "round trip: owned map")
	_check(_game.switch_smashed, "round trip: switch_smashed")
	_check(_game.get_small_keys("dungeon_1") == 2, "round trip: dungeon 1 keys")
	_check(_game.get_small_keys("dungeon_2") == 1, "round trip: dungeon 2 keys")
	_check(_game.has_dungeon_map("dungeon_1"), "round trip: dungeon map")
	_check(_game.has_wayfinder("dungeon_1"), "round trip: wayfinder")
	_check(_game.has_boss_key("dungeon_1"), "round trip: boss key")
	_check(_game.is_door_unlocked("d1_lock_1"), "round trip: lock 1")
	_check(_game.is_door_unlocked("d1_lock_2"), "round trip: lock 2")
	_check(_game.is_chest_opened("d1_guard_key1"), "round trip: guard chest")
	_check(_game.is_chest_opened("d1_map_dungeon_map"), "round trip: map chest")
	_check(_game.has_flag("d1_vine_west"), "round trip: room flag")
	_check(_game.is_room_visited("d1_entrance"), "round trip: visited entrance")
	_check(_game.is_room_visited("d1_guard_room"), "round trip: visited guard room")
	_check(_game.player_max_health == 8, "round trip: max health")
	_check(_game.player_health == 5, "round trip: health")
	_check(_game.currency == 37, "round trip: currency")
	_check(_game._defeated.has("res://rooms/d1_guard_room.tscn#Enemy"), "round trip: defeated enemy")

	var after: Dictionary = _game.capture_save()
	for key in ["seed", "shuffle_mode", "scene_path", "current_room_id", "equipped_path", "player_health", "player_max_health", "currency", "switch_smashed"]:
		_check(str(before[key]) == str(after[key]), "round trip: field %s" % key)


func _test_missing_slot() -> void:
	var result: Dictionary = _game.saves().read_slot(2)
	_check(int(result["status"]) == SaveData.Status.MISSING, "missing: status")
	_check(not _game.load_slot(2), "missing: load returns false")


func _test_corrupt_slot() -> void:
	_write_raw(1, "{ this is not json")
	var result: Dictionary = _game.saves().read_slot(1)
	_check(int(result["status"]) == SaveData.Status.CORRUPT, "corrupt json: status")
	_check(not _game.load_slot(1), "corrupt json: load returns false")


func _test_empty_file() -> void:
	_write_raw(1, "")
	var result: Dictionary = _game.saves().read_slot(1)
	_check(int(result["status"]) == SaveData.Status.CORRUPT, "empty file: status")


func _test_wrong_types() -> void:
	_write_raw(1, JSON.stringify({"version": 1, "collected_paths": 12, "player_health": 4}))
	var result: Dictionary = _game.saves().read_slot(1)
	_check(int(result["status"]) == SaveData.Status.CORRUPT, "wrong types: collected_paths")
	_write_raw(1, JSON.stringify({"version": 99, "player_health": 4}))
	result = _game.saves().read_slot(1)
	_check(int(result["status"]) == SaveData.Status.CORRUPT, "wrong types: future version")
	_write_raw(1, JSON.stringify({"player_health": 4}))
	result = _game.saves().read_slot(1)
	_check(int(result["status"]) == SaveData.Status.CORRUPT, "wrong types: no version")


func _test_future_fields_and_seed() -> void:
	var record: Dictionary = _game.saves().empty_record()
	record["seed"] = 7
	record["shuffle_mode"] = "global"
	record["saved_at"] = 100
	record["future_randomizer_table"] = {"chest": "bow"}
	_write_raw(1, JSON.stringify(record))
	var result: Dictionary = _game.saves().read_slot(1)
	_check(int(result["status"]) == SaveData.Status.OK, "future fields: still readable")
	_check(int(result["data"]["seed"]) == 7, "future fields: seed kept")
	_check(str(result["data"]["shuffle_mode"]) == "global", "future fields: shuffle kept")
	_check(result["data"].has("extras"), "future fields: extras bag")
	_check((result["data"]["extras"] as Dictionary).has("future_randomizer_table"), "future fields: unknown key kept")
	record["overworld_screen"] = "D4"
	record["player_x"] = 160.0
	record["player_y"] = 120.0
	record["scene_path"] = "res://overworld.tscn"
	_write_raw(1, JSON.stringify(record))
	result = _game.saves().read_slot(1)
	_check(int(result["status"]) == SaveData.Status.OK, "overworld: readable")
	_check(str(result["data"]["overworld_screen"]) == "D4", "overworld: screen id")
	_check(is_equal_approx(float(result["data"]["player_x"]), 160.0), "overworld: player_x")
	_check(str(result["data"]["scene_path"]) == "res://overworld.tscn", "overworld: scene path")


func _test_load_does_not_clobber_on_corrupt() -> void:
	_game.reset_run()
	_game.currency = 55
	_game.player_health = 3
	_write_raw(1, "<<<<")
	_check(not _game.load_slot(1), "clobber: corrupt load fails")
	_check(_game.currency == 55, "clobber: currency kept")
	_check(_game.player_health == 3, "clobber: health kept")


func _test_slots_are_independent() -> void:
	_game.reset_run()
	_game.currency = 10
	_check(_game.save_slot(0), "slots: save 0")
	_game.currency = 20
	_check(_game.save_slot(2), "slots: save 2")
	_game.reset_run()
	_check(_game.load_slot(0), "slots: load 0")
	_check(_game.currency == 10, "slots: slot 0 currency")
	_check(_game.load_slot(2), "slots: load 2")
	_check(_game.currency == 20, "slots: slot 2 currency")
	_check(_game.continue_slot() == 2, "slots: continue uses last slot")


func _check(ok: bool, label: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		push_error("FAIL: " + label)
		print("FAIL: " + label)


func _write_raw(slot: int, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_DIR))
	var file := FileAccess.open(_game.saves().slot_path(slot), FileAccess.WRITE)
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
