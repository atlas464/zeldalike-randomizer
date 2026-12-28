class_name Dungeon2MapData
extends RefCounted
## Layout of Dungeon 2 for the pause-screen map, from docs/DUNGEON_2.md.
## Upper-floor rooms share a coord with the floor below and set upper = true.

const DUNGEON_NAME := "Dungeon 2"

const ROOMS: Array[Dictionary] = [
	{"id": "d2_entrance", "coord": Vector2i(1, 0), "name": "Entrance", "chests": []},
	{"id": "d2_root_guard", "coord": Vector2i(0, 0), "name": "Root Guard", "chests": ["d2_guard_key1"]},
	{"id": "d2_map_alcove", "coord": Vector2i(-1, 0), "name": "Map Alcove", "chests": ["d2_map_dungeon_map", "d2_c2_emberseed"]},
	{"id": "d2_branch_ledge", "coord": Vector2i(2, 0), "name": "Branch Ledge", "chests": ["d2_branch_optional", "d2_branch_far_ledge"]},
	{"id": "d2_canopy_hub", "coord": Vector2i(1, 1), "name": "Canopy Hub", "chests": ["d2_hub_optional"]},
	{"id": "d2_west_walkway", "coord": Vector2i(0, 1), "name": "West Walkway", "chests": ["d2_c2_galeleaf"]},
	{"id": "d2_miniboss", "coord": Vector2i(0, 2), "name": "Mini-boss Room", "chests": ["d2_miniboss_vine_whip"]},
	{"id": "d2_swing_nook", "coord": Vector2i(-1, 1), "name": "Swing Nook", "chests": ["d2_swingnook_key2"]},
	{"id": "d2_upper_hall", "coord": Vector2i(1, 2), "name": "Upper Hall", "chests": []},
	{"id": "d2_bridge_walk", "coord": Vector2i(2, 1), "name": "Bridge Walk", "chests": ["d2_bridge_key3"]},
	{"id": "d2_wayfinder_perch", "coord": Vector2i(3, 1), "name": "Wayfinder Perch", "chests": ["d2_wayfinder_wayfinder"]},
	{"id": "d2_split_landing", "coord": Vector2i(2, 2), "name": "Split Landing", "chests": []},
	{"id": "d2_boss_key_loft", "coord": Vector2i(2, 3), "name": "Boss Key Loft", "chests": ["d2_bosskey_boss_key"]},
	{"id": "d2_switch_bough", "coord": Vector2i(3, 2), "name": "Switch Bough", "chests": []},
	{"id": "d2_crown_perch", "coord": Vector2i(3, 3), "name": "Crown Perch", "chests": ["d2_c2_tidepearl"], "upper": true},
	{"id": "d2_high_bough", "coord": Vector2i(2, 3), "name": "High Bough", "chests": ["d2_highbough_bonus", "d2_c2_thornbloom"], "upper": true},
	{"id": "d2_boss_antechamber", "coord": Vector2i(1, 3), "name": "Boss Antechamber", "chests": []},
	{"id": "d2_boss_room", "coord": Vector2i(1, 4), "name": "Boss Room", "chests": ["d2_boss_heart"], "boss": true},
]

const LINKS: Array[Dictionary] = [
	{"a": Vector2i(-1, 0), "b": Vector2i(0, 0), "kind": "open"},
	{"a": Vector2i(0, 0), "b": Vector2i(1, 0), "kind": "open"},
	{"a": Vector2i(1, 0), "b": Vector2i(2, 0), "kind": "open"},
	{"a": Vector2i(1, 0), "b": Vector2i(1, 1), "kind": "open"},
	{"a": Vector2i(0, 0), "b": Vector2i(0, 1), "kind": "open"},
	{"a": Vector2i(0, 1), "b": Vector2i(1, 1), "kind": "open"},
	{"a": Vector2i(-1, 1), "b": Vector2i(0, 1), "kind": "whip"},
	{"a": Vector2i(0, 1), "b": Vector2i(0, 2), "kind": "lock"},
	{"a": Vector2i(1, 1), "b": Vector2i(1, 2), "kind": "open"},
	{"a": Vector2i(1, 2), "b": Vector2i(1, 3), "kind": "open"},
	{"a": Vector2i(1, 1), "b": Vector2i(2, 1), "kind": "whip"},
	{"a": Vector2i(2, 1), "b": Vector2i(3, 1), "kind": "open"},
	{"a": Vector2i(2, 1), "b": Vector2i(2, 2), "kind": "open"},
	{"a": Vector2i(2, 2), "b": Vector2i(2, 3), "kind": "lock"},
	{"a": Vector2i(2, 2), "b": Vector2i(3, 2), "kind": "lock"},
	{"a": Vector2i(2, 3), "b": Vector2i(1, 3), "kind": "drop"},
	{"a": Vector2i(3, 2), "b": Vector2i(3, 3), "kind": "whip"},
	{"a": Vector2i(3, 3), "b": Vector2i(2, 3), "kind": "whip"},
	{"a": Vector2i(1, 3), "b": Vector2i(1, 4), "kind": "boss"},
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
