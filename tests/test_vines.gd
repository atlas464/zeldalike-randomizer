extends "res://tests/assertions.gd"
## Vine curtains burn away and stay gone for the rest of the run.

const Helpers := preload("res://tests/helpers.gd")


func test_ignite_burns_the_curtain_and_saves_the_flag() -> void:
	var vine: VineCurtain = await Helpers.spawn_vine(tree, "test_vine")
	assert_false(vine.is_burned)
	assert_false(Game.has_flag("test_vine"))
	vine.ignite()
	assert_true(vine.is_burned)
	assert_true(Game.has_flag("test_vine"))
	vine.ignite()
	assert_true(vine.is_burned, "a second ignite is a no-op")
	Helpers.free_node(vine)


func test_burned_curtain_starts_cleared_after_reload() -> void:
	Game.set_flag("test_vine_reload")
	var vine: VineCurtain = await Helpers.spawn_vine(tree, "test_vine_reload")
	assert_true(vine.is_burned, "saved flag keeps the curtain burned")
	assert_false(vine.visible)
	Helpers.free_node(vine)


func test_west_key_vine_stays_burned_after_leaving() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_west_key.tscn")
	assert_not_null(scene)
	var vine := scene.get_node("VineEast") as VineCurtain
	assert_eq(vine.flag_id, "d1_vine_west_key")
	assert_false(vine.is_burned)
	vine.ignite()
	assert_true(Game.has_flag("d1_vine_west_key"))
	scene = await Helpers.load_scene(tree, "res://rooms/d1_entrance.tscn")
	scene = await Helpers.load_scene(tree, "res://rooms/d1_west_key.tscn")
	vine = scene.get_node("VineEast") as VineCurtain
	assert_true(vine.is_burned, "burned vine stays cleared on return")
