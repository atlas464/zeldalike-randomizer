class_name Dungeon3MapData
extends RefCounted
## Layout of Dungeon 3 for the pause-screen map, from docs/DUNGEON_3.md.
## Upper-terrace rooms share a coord with the floor below and set upper = true.

const DUNGEON_NAME := "Dungeon 3"

const ROOMS: Array[Dictionary] = [
	{"id": "d3_entrance", "coord": Vector2i(1, 0), "name": "Entrance", "chests": []},
	{"id": "d3_guard_court", "coord": Vector2i(0, 0), "name": "Guard Court", "chests": ["d3_guard_key1"]},
	{"id": "d3_map_alcove", "coord": Vector2i(-1, 0), "name": "Map Alcove", "chests": ["d3_map_dungeon_map", "d3_c2_emberseed"]},
	{"id": "d3_wheel_terrace", "coord": Vector2i(2, 0), "name": "Wheel Terrace", "chests": ["d3_wheel_optional", "d3_wheel_far_side", "d3_c2_vinewhip"]},
	{"id": "d3_gale_hub", "coord": Vector2i(1, 1), "name": "Gale Hub", "chests": []},
	{"id": "d3_west_gallery", "coord": Vector2i(0, 1), "name": "West Gallery", "chests": []},
	{"id": "d3_miniboss", "coord": Vector2i(0, 2), "name": "Mini-boss Room", "chests": ["d3_miniboss_galeleaf_fan"]},
	{"id": "d3_wheel_nook", "coord": Vector2i(-1, 1), "name": "Wheel Nook", "chests": ["d3_wheelnook_key2"]},
	{"id": "d3_vane_chamber", "coord": Vector2i(1, 2), "name": "Vane Chamber", "chests": ["d3_vane_bonus"]},
	{"id": "d3_sail_walk", "coord": Vector2i(2, 1), "name": "Sail Walk", "chests": ["d3_sail_key3"]},
	{"id": "d3_wayfinder_loft", "coord": Vector2i(3, 1), "name": "Wayfinder Loft", "chests": ["d3_wayfinder_wayfinder"]},
	{"id": "d3_block_yard", "coord": Vector2i(4, 1), "name": "Block Yard", "chests": ["d3_blockyard_bonus"]},
	{"id": "d3_split_court", "coord": Vector2i(2, 2), "name": "Split Court", "chests": []},
	{"id": "d3_boss_key_loft", "coord": Vector2i(2, 3), "name": "Boss Key Loft", "chests": ["d3_bosskey_boss_key"]},
	{"id": "d3_switch_terrace", "coord": Vector2i(3, 2), "name": "Switch Terrace", "chests": []},
	{"id": "d3_lookout", "coord": Vector2i(4, 2), "name": "Lookout", "chests": ["d3_lookout_bonus"]},
	{"id": "d3_west_loft", "coord": Vector2i(0, 3), "name": "West Loft", "chests": []},
	{"id": "d3_high_terrace", "coord": Vector2i(3, 3), "name": "High Terrace", "chests": ["d3_high_bonus"], "upper": true},
	{"id": "d3_cloud_loft", "coord": Vector2i(4, 3), "name": "Cloud Loft", "chests": ["d3_c2_tidepearl"], "upper": true},
	{"id": "d3_spire_loft", "coord": Vector2i(2, 3), "name": "Spire Loft", "chests": ["d3_c2_thornbloom"], "upper": true},
	{"id": "d3_boss_antechamber", "coord": Vector2i(1, 3), "name": "Boss Antechamber", "chests": []},
	{"id": "d3_boss_room", "coord": Vector2i(1, 4), "name": "Boss Room", "chests": ["d3_boss_heart"], "boss": true},
]

const LINKS: Array[Dictionary] = [
	{"a": Vector2i(-1, 0), "b": Vector2i(0, 0), "kind": "open"},
	{"a": Vector2i(0, 0), "b": Vector2i(1, 0), "kind": "open"},
	{"a": Vector2i(1, 0), "b": Vector2i(2, 0), "kind": "open"},
	{"a": Vector2i(1, 0), "b": Vector2i(1, 1), "kind": "open"},
	{"a": Vector2i(0, 0), "b": Vector2i(0, 1), "kind": "open"},
	{"a": Vector2i(0, 1), "b": Vector2i(1, 1), "kind": "open"},
	{"a": Vector2i(-1, 1), "b": Vector2i(0, 1), "kind": "fan"},
	{"a": Vector2i(0, 1), "b": Vector2i(0, 2), "kind": "lock"},
	{"a": Vector2i(1, 1), "b": Vector2i(2, 1), "kind": "fan"},
	{"a": Vector2i(2, 1), "b": Vector2i(3, 1), "kind": "open"},
	{"a": Vector2i(3, 1), "b": Vector2i(4, 1), "kind": "fan"},
	{"a": Vector2i(2, 1), "b": Vector2i(2, 2), "kind": "open"},
	{"a": Vector2i(2, 2), "b": Vector2i(2, 3), "kind": "lock"},
	{"a": Vector2i(2, 2), "b": Vector2i(3, 2), "kind": "lock"},
	{"a": Vector2i(3, 2), "b": Vector2i(4, 2), "kind": "open"},
	{"a": Vector2i(2, 2), "b": Vector2i(1, 2), "kind": "fan"},
	{"a": Vector2i(1, 2), "b": Vector2i(1, 3), "kind": "open"},
	{"a": Vector2i(0, 3), "b": Vector2i(1, 3), "kind": "open"},
	{"a": Vector2i(3, 2), "b": Vector2i(3, 3), "kind": "fan"},
	{"a": Vector2i(3, 3), "b": Vector2i(4, 3), "kind": "open"},
	{"a": Vector2i(2, 3), "b": Vector2i(2, 3), "kind": "fan"},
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
