extends "res://tests/assertions.gd"
## Save/load round trips for the Dungeon 3 saved flags written by
## wind_wheel.gd, shortcut_gate.gd and gust_block.gd (plus fog_bank.gd, which
## saves the same way). Each test triggers the node in its room, saves to a
## slot, resets the run, loads the slot, reloads the room, and checks the node
## comes back in its triggered state. Uses user://test_d3_flag_saves so real
## slots stay untouched.

const Helpers := preload("res://tests/helpers.gd")
const TEST_DIR := "user://test_d3_flag_saves"
const FAN := "res://items/galeleaf_fan.tres"


func _fan() -> ItemData:
	return load(FAN) as ItemData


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


## Saves slot 0, wipes the run, and loads slot 0 again.
func _save_reset_load(label: String) -> void:
	assert_true(Game.save_slot(0), "%s: save writes" % label)
	Game.reset_run()
	assert_true(Game.load_slot(0), "%s: load reads" % label)


func _reload(path: String) -> Node:
	await Helpers.load_scene(tree, "res://rooms/d3_entrance.tscn")
	return await Helpers.load_scene(tree, path)


func test_wind_wheel_flag_survives_save_and_load() -> void:
	_prepare()
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_east_lock.tscn")
	var wheel := scene.get_node("EastWheel") as WindWheel
	assert_eq(wheel.get_flag_id(), "d3_east_wheel")
	assert_false(wheel.is_spun, "wheel starts unspun")
	wheel.receive_gust(Vector2.RIGHT, _fan())
	assert_true(wheel.is_spun, "fan gust spins the wheel")
	assert_true(Game.has_flag("d3_east_wheel"), "spinning sets the wheel flag")

	await _save_reset_load("wind wheel")
	assert_true(Game.has_flag("d3_east_wheel"), "wheel flag survives save and load")

	scene = await _reload("res://rooms/d3_east_lock.tscn")
	wheel = scene.get_node("EastWheel") as WindWheel
	assert_true(wheel.is_spun, "wheel restores its spun state from the loaded flag")
	_cleanup()


func test_upper_vane_wheel_restores_the_vane_switch_after_load() -> void:
	_prepare()
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_2f_vane.tscn")
	var wheel := scene.get_node("UpperVane") as WindWheel
	var seal := scene.get_node("SanctumSeal") as WindSeal
	assert_eq(wheel.game_switch, "vane")
	assert_false(Game.vane_wheel_spun)
	wheel.receive_gust(Vector2.LEFT, _fan())
	assert_true(Game.has_flag("d3_upper_vane"), "upper vane sets its own flag")
	assert_true(Game.vane_wheel_spun, "upper vane sets the saved vane switch")
	await tree.physics_frame
	assert_true(seal.get_node("CollisionShape2D").disabled, "sanctum seal opens with the vane")

	await _save_reset_load("upper vane")
	assert_true(Game.has_flag("d3_upper_vane"), "upper vane flag survives load")
	assert_true(Game.vane_wheel_spun, "vane switch survives load")
	scene = await _reload("res://rooms/d3_2f_vane.tscn")
	wheel = scene.get_node("UpperVane") as WindWheel
	seal = scene.get_node("SanctumSeal") as WindSeal
	assert_true(wheel.is_spun, "upper vane restores spun on room load")
	await tree.physics_frame
	assert_true(seal.get_node("CollisionShape2D").disabled, "sanctum seal stays open after load")
	assert_eq(seal.collision_layer, 0, "open seal has no collision layer")
	_cleanup()


func test_shortcut_gate_flag_survives_save_and_load() -> void:
	_prepare()
	# The marked side of each shortcut (d3_ne_vault, d3_boss_key, d3_north_fog)
	# has an UnlockShortcut node (room_unlock.gd) that sets the flag on entry.
	var before: Node = await Helpers.load_scene(tree, "res://rooms/d3_east_lock.tscn")
	var far := before.get_node("ShortcutGate") as ShortcutGate
	await Helpers.wait_frames(tree)
	assert_false(far.is_open, "far side starts closed before the vault is visited")
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_ne_vault.tscn")
	var gate := scene.get_node("ShortcutGate") as ShortcutGate
	assert_eq(gate.get_flag_id(), "d3_shortcut_ne_vault")
	assert_true(gate.unlock_on_touch, "vault side unlocks on touch")
	assert_not_null(scene.get_node_or_null("UnlockShortcut"), "vault has the entry unlock")
	await Helpers.wait_frames(tree)
	assert_true(Game.has_flag("d3_shortcut_ne_vault"), "entering the vault sets the shortcut flag")
	assert_true(gate.is_open, "vault-side gate opens")

	await _save_reset_load("shortcut gate")
	assert_true(Game.has_flag("d3_shortcut_ne_vault"), "shortcut flag survives save and load")

	scene = await _reload("res://rooms/d3_ne_vault.tscn")
	gate = scene.get_node("ShortcutGate") as ShortcutGate
	await Helpers.wait_frames(tree)
	await tree.physics_frame
	assert_true(gate.is_open, "gate restores open from the loaded flag")
	assert_true(gate.get_node("CollisionShape2D").disabled, "restored gate is passable")

	scene = await _reload("res://rooms/d3_east_lock.tscn")
	gate = scene.get_node("ShortcutGate") as ShortcutGate
	await Helpers.wait_frames(tree)
	await tree.physics_frame
	assert_eq(gate.get_flag_id(), "d3_shortcut_ne_vault", "far side shares the flag")
	assert_true(gate.is_open, "far side of the shortcut is open too after load")
	_cleanup()


func test_gust_block_flag_survives_save_and_load() -> void:
	_prepare()
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_item_vault.tscn")
	var block := scene.get_node("PushBlock") as GustBlock
	assert_eq(block.get_flag_id(), "d3_item_block")
	assert_false(block.is_cleared, "block starts wedged")
	var start := block.global_position
	block.receive_gust(Vector2.RIGHT, _fan())
	assert_true(block.is_cleared, "fan gust clears the block")
	assert_true(Game.has_flag("d3_item_block"), "clearing sets the block flag")
	assert_ne(block.global_position, start, "cleared block moves aside")

	await _save_reset_load("gust block")
	assert_true(Game.has_flag("d3_item_block"), "block flag survives save and load")

	scene = await _reload("res://rooms/d3_item_vault.tscn")
	block = scene.get_node("PushBlock") as GustBlock
	await tree.physics_frame
	assert_true(block.is_cleared, "block restores cleared from the loaded flag")
	assert_eq(block.global_position, block.cleared_position, "restored block sits at its cleared position")
	assert_true(block.get_node("CollisionShape2D").disabled, "restored block is passable")
	assert_eq(block.collision_layer, 0, "restored block has no collision layer")
	_cleanup()


func test_fog_bank_flag_survives_save_and_load() -> void:
	_prepare()
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_north_fog.tscn")
	var fog := scene.get_node("FogNorth") as FogBank
	assert_eq(fog.get_flag_id(), "d3_fog_north_up")
	assert_false(fog.is_cleared, "fog starts in place")
	fog.receive_gust(Vector2.UP, _fan())
	assert_true(fog.is_cleared, "fan gust clears the fog")
	assert_true(Game.has_flag("d3_fog_north_up"), "clearing sets the fog flag")

	await _save_reset_load("fog bank")
	assert_true(Game.has_flag("d3_fog_north_up"), "fog flag survives save and load")

	scene = await _reload("res://rooms/d3_north_fog.tscn")
	fog = scene.get_node("FogNorth") as FogBank
	await tree.physics_frame
	assert_true(fog.is_cleared, "fog restores cleared from the loaded flag")
	assert_false(fog.visible, "restored fog is hidden")
	var other := scene.get_node("FogWest") as FogBank
	assert_false(other.is_cleared, "an uncleared fog bank stays in place after load")
	_cleanup()


func test_untriggered_flags_stay_unset_after_save_and_load() -> void:
	_prepare()
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_item_vault.tscn")
	assert_not_null(scene)
	await _save_reset_load("untouched room")
	assert_false(Game.has_flag("d3_item_block"), "untouched block flag stays unset")
	assert_false(Game.has_flag("d3_item_wheel"), "untouched wheel flag stays unset")
	scene = await _reload("res://rooms/d3_item_vault.tscn")
	assert_false((scene.get_node("PushBlock") as GustBlock).is_cleared, "untouched block stays wedged")
	assert_false((scene.get_node("TargetWheel") as WindWheel).is_spun, "untouched wheel stays unspun")
	_cleanup()
