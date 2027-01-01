extends "res://tests/assertions.gd"
## Overworld clock-face entrances: twelve labeled doors, D1-D3 open, the rest closed.

const Helpers := preload("res://tests/helpers.gd")
const OverworldEntrances := preload("res://overworld_entrances.gd")

const EXPECTED_LABELS: PackedStringArray = [
	"Dungeon 1",
	"Dungeon 2",
	"Dungeon 3",
	"Dungeon 4",
	"Dungeon 5",
	"Dungeon 6",
	"Dungeon 7",
	"Dungeon 8",
	"Dungeon 9",
	"Dungeon 10",
	"Overworld",
	"Tower",
]


func test_overworld_has_twelve_clock_doors_with_labels() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://overworld.tscn")
	assert_not_null(scene)
	assert_eq(OverworldEntrances.ENTRANCES.size(), 12, "twelve entrance data entries")
	for i in 12:
		var hour := i + 1
		var entry: Dictionary = OverworldEntrances.ENTRANCES[i]
		assert_eq(int(entry.get("hour", 0)), hour, "clock hour order")
		assert_eq(str(entry.get("label", "")), EXPECTED_LABELS[i], "label for hour %d" % hour)
		var door := scene.get_node_or_null("Door%d" % hour) as Door
		assert_not_null(door, "Door%d exists" % hour)
		if door == null:
			continue
		assert_eq(door.position, OverworldEntrances.door_position(hour), "Door%d sits on its clock spot" % hour)
		var offset := door.position - OverworldEntrances.CENTER
		var angle := atan2(offset.x, -offset.y)
		if angle < 0.0:
			angle += TAU
		var expected := deg_to_rad(float(hour % 12) * 30.0)
		assert_true(abs(angle - expected) < 0.08, "Door%d sits at clock hour %d" % [hour, hour])
	assert_eq(OverworldEntrances.door_position(12), Vector2(960, 192), "hour 12 is the top of the clock")
	assert_eq(OverworldEntrances.door_position(3), Vector2(1308, 540), "hour 3 is the right of the clock")
	assert_eq(OverworldEntrances.door_position(6), Vector2(960, 888), "hour 6 is the bottom of the clock")
	assert_eq(OverworldEntrances.door_position(9), Vector2(612, 540), "hour 9 is the left of the clock")


func test_dungeon_1_2_and_3_doors_lead_to_their_entrances() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://overworld.tscn")
	assert_not_null(scene)
	var d1 := scene.get_node_or_null("Door1") as Door
	var d2 := scene.get_node_or_null("Door2") as Door
	var d3 := scene.get_node_or_null("Door3") as Door
	assert_not_null(d1, "Dungeon 1 entrance door")
	assert_not_null(d2, "Dungeon 2 entrance door")
	assert_not_null(d3, "Dungeon 3 entrance door")
	assert_eq(d1.target_scene_path, "res://rooms/d1_entrance.tscn")
	assert_eq(d1.arrival_marker, "FromSouth")
	assert_eq(d2.target_scene_path, "res://rooms/d2_entrance.tscn")
	assert_eq(d2.arrival_marker, "FromSouth")
	assert_eq(d3.target_scene_path, "res://rooms/d3_entrance.tscn")
	assert_eq(d3.arrival_marker, "FromSouth")
	assert_false(d1.show_sprite)
	assert_false(d2.show_sprite)
	assert_false(d3.show_sprite)
	assert_not_null(scene.get_node_or_null("FromCave"), "Dungeon 1 return marker")
	assert_not_null(scene.get_node_or_null("FromCanopy"), "Dungeon 2 return marker")
	assert_not_null(scene.get_node_or_null("FromShrine"), "Dungeon 3 return marker")
	assert_eq((scene.get_node("FromCave") as Node2D).position, OverworldEntrances.return_position(1))
	assert_eq((scene.get_node("FromCanopy") as Node2D).position, OverworldEntrances.return_position(2))
	assert_eq((scene.get_node("FromShrine") as Node2D).position, OverworldEntrances.return_position(3))


func test_closed_clock_doors_have_no_destination() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://overworld.tscn")
	assert_not_null(scene)
	for hour in range(4, 13):
		var door := scene.get_node_or_null("Door%d" % hour) as Door
		assert_not_null(door, "Door%d exists" % hour)
		if door == null:
			continue
		assert_eq(door.target_scene_path, "", "hour %d stays closed" % hour)
		assert_eq(door.closed_message, "Not built yet", "hour %d closed message" % hour)
		assert_true(OverworldEntrances.is_closed(OverworldEntrances.ENTRANCES[hour - 1]))


func test_dungeon_1_entrance_returns_to_the_overworld() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_entrance.tscn")
	assert_not_null(scene)
	var door := scene.get_node_or_null("DoorSouth") as Door
	assert_not_null(door, "Dungeon 1 entrance south door")
	assert_eq(door.target_scene_path, "res://overworld.tscn")
	assert_eq(door.arrival_marker, "FromCave")


func test_dungeon_2_entrance_returns_to_the_overworld() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d2_entrance.tscn")
	assert_not_null(scene)
	var door := scene.get_node_or_null("DoorSouth") as Door
	assert_not_null(door, "Dungeon 2 entrance south door")
	assert_eq(door.target_scene_path, "res://overworld.tscn")
	assert_eq(door.arrival_marker, "FromCanopy")


func test_dungeon_3_entrance_returns_to_the_overworld() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_entrance.tscn")
	assert_not_null(scene)
	var door := scene.get_node_or_null("DoorSouth") as Door
	assert_not_null(door, "Dungeon 3 entrance south door")
	assert_eq(door.target_scene_path, "res://overworld.tscn")
	assert_eq(door.arrival_marker, "FromShrine")


func test_walking_into_dungeon_doors_and_back_returns_to_the_matching_marker() -> void:
	await _walk_in_and_out("Door1", "res://rooms/d1_entrance.tscn", "FromCave")
	await _walk_in_and_out("Door2", "res://rooms/d2_entrance.tscn", "FromCanopy")
	await _walk_in_and_out("Door3", "res://rooms/d3_entrance.tscn", "FromShrine")


func test_closed_door_shows_not_built_yet_and_stays_on_the_overworld() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://overworld.tscn")
	assert_not_null(scene)
	var player := scene.get_node("Player") as Player
	var door := scene.get_node("Door4") as Door
	await Helpers.stand_in_doorway(tree, player, door)
	await Helpers.wait_frames(tree, 4)
	Helpers.release_door_push()
	assert_eq(tree.current_scene.scene_file_path, "res://overworld.tscn")
	var overlay := tree.root.get_node("HeldItemOverlay")
	assert_eq(str(overlay.get("_message")), "Not built yet")
	Helpers.dismiss_overlay()


func _walk_in_and_out(door_name: String, entrance_path: String, return_marker: String) -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://overworld.tscn")
	assert_not_null(scene)
	var player := scene.get_node("Player") as Player
	var door := scene.get_node(door_name) as Door
	await Helpers.stand_in_doorway(tree, player, door)
	await Helpers.wait_for_scene_change(tree, "res://overworld.tscn")
	assert_eq(tree.current_scene.scene_file_path, entrance_path, "%s enters %s" % [door_name, entrance_path])
	var entrance := tree.current_scene
	var exit_door := entrance.get_node("DoorSouth") as Door
	var hero := entrance.get_node("Player") as Player
	await Helpers.stand_in_doorway(tree, hero, exit_door)
	await Helpers.wait_for_scene_change(tree, entrance_path)
	assert_eq(tree.current_scene.scene_file_path, "res://overworld.tscn", "%s returns to the overworld" % door_name)
	var marker := tree.current_scene.get_node(return_marker) as Node2D
	var returned := tree.current_scene.get_node("Player") as Player
	assert_eq(returned.position, marker.position, "%s returns in front of its clock door" % door_name)
