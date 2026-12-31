class_name OverworldEntrances
extends RefCounted
## Clock-face overworld doors on Ember Clearing. Destinations live here so
## wiring a closed door later is one target_scene_path change.

const CLOSED_MESSAGE := "Not built yet"
const CENTER := Vector2(960, 540)
const RADIUS := 348.0
const RETURN_INSET := 156.0
const LABEL_OUTSET := 60.0

## Hour 1 is Dungeon 1, clockwise through Dungeon 10, then Overworld at 11
## and Tower at 12. Empty target_scene_path keeps the door closed.
const ENTRANCES: Array[Dictionary] = [
	{
		"hour": 1,
		"label": "Dungeon 1",
		"door": "Door1",
		"target_scene_path": "res://rooms/d1_entrance.tscn",
		"arrival_marker": "FromSouth",
		"return_marker": "FromCave",
	},
	{
		"hour": 2,
		"label": "Dungeon 2",
		"door": "Door2",
		"target_scene_path": "res://rooms/d2_entrance.tscn",
		"arrival_marker": "FromSouth",
		"return_marker": "FromCanopy",
	},
	{
		"hour": 3,
		"label": "Dungeon 3",
		"door": "Door3",
		"target_scene_path": "res://rooms/d3_entrance.tscn",
		"arrival_marker": "FromSouth",
		"return_marker": "FromShrine",
	},
	{
		"hour": 4,
		"label": "Dungeon 4",
		"door": "Door4",
		"target_scene_path": "",
		"arrival_marker": "",
		"return_marker": "",
	},
	{
		"hour": 5,
		"label": "Dungeon 5",
		"door": "Door5",
		"target_scene_path": "",
		"arrival_marker": "",
		"return_marker": "",
	},
	{
		"hour": 6,
		"label": "Dungeon 6",
		"door": "Door6",
		"target_scene_path": "",
		"arrival_marker": "",
		"return_marker": "",
	},
	{
		"hour": 7,
		"label": "Dungeon 7",
		"door": "Door7",
		"target_scene_path": "",
		"arrival_marker": "",
		"return_marker": "",
	},
	{
		"hour": 8,
		"label": "Dungeon 8",
		"door": "Door8",
		"target_scene_path": "",
		"arrival_marker": "",
		"return_marker": "",
	},
	{
		"hour": 9,
		"label": "Dungeon 9",
		"door": "Door9",
		"target_scene_path": "",
		"arrival_marker": "",
		"return_marker": "",
	},
	{
		"hour": 10,
		"label": "Dungeon 10",
		"door": "Door10",
		"target_scene_path": "",
		"arrival_marker": "",
		"return_marker": "",
	},
	{
		"hour": 11,
		"label": "Overworld",
		"door": "Door11",
		"target_scene_path": "",
		"arrival_marker": "",
		"return_marker": "",
	},
	{
		"hour": 12,
		"label": "Tower",
		"door": "Door12",
		"target_scene_path": "",
		"arrival_marker": "",
		"return_marker": "",
	},
]


static func outward(hour: int) -> Vector2:
	var angle := deg_to_rad(float(hour % 12) * 30.0 - 90.0)
	return Vector2(cos(angle), sin(angle))


static func door_position(hour: int) -> Vector2:
	return (CENTER + outward(hour) * RADIUS).round()


static func return_position(hour: int) -> Vector2:
	return (door_position(hour) - outward(hour) * RETURN_INSET).round()


static func arrival_facing(hour: int) -> Vector2:
	return -outward(hour)


static func door_rotation(hour: int) -> float:
	return deg_to_rad(float(hour % 12) * 30.0)


static func label_origin(hour: int, label: String) -> Vector2:
	var door := door_position(hour)
	var center := door + outward(hour) * LABEL_OUTSET
	var width := PixelFont.text_width(label)
	return Vector2(round(center.x - width / 2.0), round(center.y - 12.0))


static func entry_for_door(door_name: String) -> Dictionary:
	for entry in ENTRANCES:
		if str(entry.get("door", "")) == door_name:
			return entry
	return {}


static func is_closed(entry: Dictionary) -> bool:
	return str(entry.get("target_scene_path", "")) == ""
