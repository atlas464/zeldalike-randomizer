class_name Dungeon2MapData
extends RefCounted
## Layout of Dungeon 2 for the pause-screen map, from docs/DUNGEON_2.md.
## Upper-floor rooms share a coord with the floor below and set upper = true.

const DUNGEON_NAME := "Dungeon 2"

const ROOMS: Array[Dictionary] = [
	{"id": "d2_entrance", "coord": Vector2i(1, 0), "name": "Entrance", "chests": []},
	{"id": "d2_hub", "coord": Vector2i(1, 1), "name": "Central Hub", "chests": ["d2_hub_chest"]},
	{"id": "d2_west_pit", "coord": Vector2i(0, 1), "name": "West Pit Hall", "chests": ["d2_west_c2_ember"]},
	{"id": "d2_nw_ledge", "coord": Vector2i(0, 2), "name": "Northwest Ledge", "chests": ["d2_nw_ledge_chest"]},
	{"id": "d2_sw_nook", "coord": Vector2i(0, 0), "name": "Southwest Nook", "chests": ["d2_sw_nook_chest"]},
	{"id": "d2_east_ascent", "coord": Vector2i(2, 1), "name": "East Ascent Hall", "chests": ["d2_east_ascent_chest"]},
	{"id": "d2_se_key", "coord": Vector2i(2, 0), "name": "Southeast Key Room", "chests": ["d2_se_key_chest"]},
	{"id": "d2_far_east", "coord": Vector2i(3, 1), "name": "Far East Cache", "chests": ["d2_far_east_chest"]},
	{"id": "d2_miniboss", "coord": Vector2i(1, 2), "name": "Mini-boss Arena", "chests": ["d2_miniboss_chest"]},
	{"id": "d2_boss_antechamber", "coord": Vector2i(2, 2), "name": "Boss Antechamber", "chests": []},
	{"id": "d2_boss_room", "coord": Vector2i(2, 3), "name": "Boss Room", "chests": ["d2_boss_heart"], "boss": true},
	{"id": "d2_2f_landing", "coord": Vector2i(2, 1), "name": "Split Landing", "chests": ["d2_2f_landing_chest", "d2_2f_landing_c2_fan"], "upper": true},
	{"id": "d2_item_chamber", "coord": Vector2i(1, 1), "name": "Item Chamber", "chests": ["d2_item_chamber_chest"], "upper": true},
	{"id": "d2_west_drop", "coord": Vector2i(0, 1), "name": "West Drop Room", "chests": [], "upper": true},
	{"id": "d2_counterweight", "coord": Vector2i(2, 2), "name": "Counterweight Room", "chests": [], "upper": true},
	{"id": "d2_boss_key", "coord": Vector2i(1, 2), "name": "Boss Key Perch", "chests": ["d2_boss_key_chest"], "upper": true},
]

const LINKS: Array[Dictionary] = [
	{"a": Vector2i(1, 0), "b": Vector2i(1, 1), "kind": "open"},
	{"a": Vector2i(1, 1), "b": Vector2i(0, 1), "kind": "open"},
	{"a": Vector2i(0, 1), "b": Vector2i(0, 0), "kind": "open"},
	{"a": Vector2i(0, 1), "b": Vector2i(0, 2), "kind": "whip"},
	{"a": Vector2i(1, 1), "b": Vector2i(2, 1), "kind": "open"},
	{"a": Vector2i(2, 1), "b": Vector2i(2, 0), "kind": "open"},
	{"a": Vector2i(2, 1), "b": Vector2i(3, 1), "kind": "whip"},
	{"a": Vector2i(1, 1), "b": Vector2i(1, 2), "kind": "switch_whip"},
	{"a": Vector2i(1, 2), "b": Vector2i(2, 2), "kind": "open"},
	{"a": Vector2i(2, 2), "b": Vector2i(2, 1), "kind": "drop"},
	{"a": Vector2i(2, 2), "b": Vector2i(2, 3), "kind": "boss"},
	{"a": Vector2i(2, 1), "b": Vector2i(2, 1), "kind": "lock"},
	{"a": Vector2i(2, 1), "b": Vector2i(1, 1), "kind": "lock"},
	{"a": Vector2i(2, 1), "b": Vector2i(2, 2), "kind": "lock"},
	{"a": Vector2i(1, 1), "b": Vector2i(0, 1), "kind": "whip"},
	{"a": Vector2i(2, 2), "b": Vector2i(1, 2), "kind": "whip"},
	{"a": Vector2i(1, 1), "b": Vector2i(1, 1), "kind": "drop"},
	{"a": Vector2i(0, 1), "b": Vector2i(0, 1), "kind": "drop"},
	{"a": Vector2i(1, 2), "b": Vector2i(1, 2), "kind": "drop"},
]


static func bounds() -> Rect2i:
	var lo := Vector2i(999, 999)
	var hi := Vector2i(-999, -999)
	for room in ROOMS:
		var c: Vector2i = room["coord"]
		lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
		hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	return Rect2i(lo, hi - lo + Vector2i.ONE)


static func find_room(room_id: String) -> Dictionary:
	for room in ROOMS:
		if room["id"] == room_id:
			return room
	return {}


static func room_at(coord: Vector2i) -> Dictionary:
	for room in ROOMS:
		if room["coord"] == coord and not room.get("upper", false):
			return room
	for room in ROOMS:
		if room["coord"] == coord:
			return room
	return {}


static func unopened_chests(room: Dictionary) -> PackedStringArray:
	var ids := PackedStringArray()
	for id in room.get("chests", []):
		if not Game.is_chest_opened(id):
			ids.append(id)
	return ids
