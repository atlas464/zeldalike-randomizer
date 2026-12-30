extends "res://tests/assertions.gd"
## Wind wheels stay spun, fog banks stay cleared, and lifts run both ways once started.

const Helpers := preload("res://tests/helpers.gd")


func test_wheel_spins_from_a_fan_gust_and_stays_spun() -> void:
	var wheel := (load("res://wind_wheel.tscn") as PackedScene).instantiate() as WindWheel
	wheel.flag_id = "test_wheel"
	tree.root.add_child(wheel)
	await Helpers.wait_frames(tree)
	assert_false(wheel.is_spun)
	var fan := load("res://items/galeleaf_fan.tres") as ItemData
	wheel.receive_gust(Vector2.RIGHT, fan)
	assert_true(wheel.is_spun)
	assert_true(Game.has_flag("test_wheel"))
	Helpers.free_node(wheel)
	var again := (load("res://wind_wheel.tscn") as PackedScene).instantiate() as WindWheel
	again.flag_id = "test_wheel"
	tree.root.add_child(again)
	await Helpers.wait_frames(tree)
	assert_true(again.is_spun, "spun wheel stays spun after reload")
	Helpers.free_node(again)


func test_fog_bank_clears_and_stays_clear() -> void:
	var fog := (load("res://fog_bank.tscn") as PackedScene).instantiate() as FogBank
	fog.flag_id = "test_fog"
	tree.root.add_child(fog)
	await Helpers.wait_frames(tree)
	assert_false(fog.is_cleared)
	var fan := load("res://items/galeleaf_fan.tres") as ItemData
	fog.receive_gust(Vector2.RIGHT, fan)
	assert_true(fog.is_cleared)
	assert_true(Game.has_flag("test_fog"))
	Helpers.free_node(fog)
	var again := (load("res://fog_bank.tscn") as PackedScene).instantiate() as FogBank
	again.flag_id = "test_fog"
	tree.root.add_child(again)
	await Helpers.wait_frames(tree)
	assert_true(again.is_cleared, "cleared fog stays clear after reload")
	Helpers.free_node(again)


func test_lift_stays_idle_until_its_wheel_is_spun() -> void:
	var lift := (load("res://wind_lift.tscn") as PackedScene).instantiate() as WindLift
	lift.wheel_flag = "test_lift_wheel"
	lift.target_scene_path = "res://rooms/d1_entrance.tscn"
	tree.root.add_child(lift)
	await Helpers.wait_frames(tree)
	assert_false(lift.is_started())
	Game.set_flag("test_lift_wheel")
	assert_true(lift.is_started(), "lift starts once its wheel flag is set")
	Helpers.free_node(lift)


func test_flag_door_stays_shut_until_the_flag_is_set() -> void:
	var door := (load("res://door.tscn") as PackedScene).instantiate() as Door
	door.required_flag = "test_wheel_door"
	door.target_scene_path = ""
	tree.root.add_child(door)
	await Helpers.wait_frames(tree)
	assert_false(door._is_open_now())
	Game.set_flag("test_wheel_door")
	assert_true(door._is_open_now())
	Helpers.free_node(door)
