extends "res://tests/assertions.gd"
## Overworld dungeon entrances: Dungeon 1 castle door and Dungeon 2 canopy door.

const Helpers := preload("res://tests/helpers.gd")


func test_overworld_has_dungeon_1_and_dungeon_2_entrances() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://overworld.tscn")
	assert_not_null(scene)
	var d1 := scene.get_node_or_null("DoorCave") as Door
	var d2 := scene.get_node_or_null("DoorCanopy") as Door
	assert_not_null(d1, "Dungeon 1 entrance door")
	assert_not_null(d2, "Dungeon 2 entrance door")
	assert_eq(d1.target_scene_path, "res://rooms/d1_entrance.tscn")
	assert_eq(d1.arrival_marker, "FromSouth")
	assert_eq(d2.target_scene_path, "res://rooms/d2_entrance.tscn")
	assert_eq(d2.arrival_marker, "FromSouth")
	assert_false(d1.show_sprite)
	assert_false(d2.show_sprite)
	assert_not_null(scene.get_node_or_null("FromCave"), "Dungeon 1 return marker")
	assert_not_null(scene.get_node_or_null("FromCanopy"), "Dungeon 2 return marker")
	assert_not_null(scene.get_node_or_null("CanopyEntrance"), "Dungeon 2 entrance landmark")


func test_dungeon_2_entrance_returns_to_the_overworld() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d2_entrance.tscn")
	assert_not_null(scene)
	var door := scene.get_node_or_null("DoorSouth") as Door
	assert_not_null(door, "Dungeon 2 entrance south door")
	assert_eq(door.target_scene_path, "res://overworld.tscn")
	assert_eq(door.arrival_marker, "FromCanopy")
