extends "res://tests/assertions.gd"
## Gale Switch and Vane Wheel save, turn the bridge, and open the seal.

const Helpers := preload("res://tests/helpers.gd")
const TEST_DIR := "user://test_saves_d3"


func test_gale_switch_and_vane_wheel_save_and_restore() -> void:
	_prepare()
	Game.gale_switch_spun = true
	Game.vane_wheel_spun = true
	assert_true(Game.save_slot(0), "switch save writes")
	Game.reset_run()
	assert_false(Game.gale_switch_spun, "reset clears the Gale Switch")
	assert_false(Game.vane_wheel_spun, "reset clears the Vane Wheel")
	assert_true(Game.load_slot(0), "switch save loads")
	assert_true(Game.gale_switch_spun, "Gale Switch stays spun after load")
	assert_true(Game.vane_wheel_spun, "Vane Wheel stays spun after load")
	_cleanup()


func test_bridge_and_seal_follow_the_saved_switches() -> void:
	Game.reset_run()
	var bridge := (load("res://wind_bridge.tscn") as PackedScene).instantiate() as WindBridge
	var seal := (load("res://wind_seal.tscn") as PackedScene).instantiate() as WindSeal
	tree.root.add_child(bridge)
	tree.root.add_child(seal)
	await Helpers.wait_frames(tree)
	assert_false(Game.gale_switch_spun)
	assert_eq(seal.collision_layer, 1, "seal starts closed")
	Game.gale_switch_spun = true
	Game.vane_wheel_spun = true
	bridge.refresh()
	seal.refresh()
	assert_eq(seal.collision_layer, 0, "seal opens with the Vane Wheel")
	Helpers.free_node(bridge)
	Helpers.free_node(seal)
	Game.reset_run()


func _prepare() -> void:
	Game.autosave_enabled = false
	Game.use_save_dir(TEST_DIR)
	Game.reset_run()
	Game.current_slot = -1


func _cleanup() -> void:
	var dir := DirAccess.open(TEST_DIR)
	if dir != null:
		dir.list_dir_begin()
		var name := dir.get_next()
		while name != "":
			if not dir.current_is_dir():
				dir.remove(name)
			name = dir.get_next()
		dir.list_dir_end()
	Game.use_save_dir(SaveData.SAVE_DIR)
	Game.reset_run()
