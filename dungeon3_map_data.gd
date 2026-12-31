class_name Dungeon3MapData
extends RefCounted
## Layout of Dungeon 3 for the pause-screen map, from docs/DUNGEON_3.md.
## Upper-floor rooms share a coord with the floor below and set upper = true.

const DUNGEON_NAME := "Dungeon 3"

const ROOMS: Array[Dictionary] = [
	{"id": "d3_entrance", "coord": Vector2i(1, 0), "name": "Entrance", "chests": []},
	{"id": "d3_hub", "coord": Vector2i(1, 1), "name": "Central Vane Hub", "chests": ["d3_hub_chest"]},
	{"id": "d3_west_wind", "coord": Vector2i(0, 1), "name": "West Wind Corridor", "chests": ["d3_west_key_chest"]},
	{"id": "d3_item_vault", "coord": Vector2i(0, 2), "name": "West Item Vault", "chests": ["d3_item_vault_chest"]},
	{"id": "d3_sw_basin", "coord": Vector2i(0, 0), "name": "Southwest Basin", "chests": ["d3_sw_basin_chest", "d3_sw_c2_pearl"]},
	{"id": "d3_east_lock", "coord": Vector2i(2, 1), "name": "East Lock Hall", "chests": ["d3_east_lock_chest"]},
	{"id": "d3_miniboss", "coord": Vector2i(3, 1), "name": "Mini-boss Arena", "chests": ["d3_miniboss_chest"]},
	{"id": "d3_se_chamber", "coord": Vector2i(2, 0), "name": "Southeast Chamber", "chests": ["d3_se_c2_ember"]},
	{"id": "d3_ne_turbine", "coord": Vector2i(3, 2), "name": "Northeast Turbine", "chests": []},
	{"id": "d3_ne_vault", "coord": Vector2i(2, 2), "name": "Northeast Key Vault", "chests": ["d3_ne_vault_chest"]},
	{"id": "d3_north_fog", "coord": Vector2i(1, 2), "name": "North Fog Hall", "chests": ["d3_north_fog_chest"]},
	{"id": "d3_updraft", "coord": Vector2i(1, 3), "name": "North Updraft Lift", "chests": []},
	{"id": "d3_nw_cache", "coord": Vector2i(0, 3), "name": "Northwest Cache", "chests": ["d3_nw_cache_chest"]},
	{"id": "d3_2f_landing", "coord": Vector2i(1, 3), "name": "Updraft Landing", "chests": ["d3_2f_terrace_c2_whip"], "upper": true},
	{"id": "d3_2f_vane", "coord": Vector2i(1, 2), "name": "Upper Vane Switch", "chests": ["d3_2f_vane_chest"], "upper": true},
	{"id": "d3_sanctum", "coord": Vector2i(2, 2), "name": "Sanctum Gate Hall", "chests": [], "upper": true},
	{"id": "d3_boss_key", "coord": Vector2i(2, 3), "name": "Boss Key Terrace", "chests": ["d3_boss_key_chest"], "upper": true},
	{"id": "d3_boss_room", "coord": Vector2i(3, 2), "name": "Boss Room", "chests": ["d3_boss_heart"], "boss": true, "upper": true},
]

const LINKS: Array[Dictionary] = [
	{"a": Vector2i(1, 0), "b": Vector2i(1, 1), "kind": "open"},
	{"a": Vector2i(1, 1), "b": Vector2i(0, 1), "kind": "open"},
	{"a": Vector2i(0, 1), "b": Vector2i(0, 0), "kind": "open"},
	{"a": Vector2i(0, 1), "b": Vector2i(0, 2), "kind": "open"},
	{"a": Vector2i(1, 1), "b": Vector2i(2, 1), "kind": "lock"},
	{"a": Vector2i(1, 1), "b": Vector2i(1, 2), "kind": "lock"},
	{"a": Vector2i(2, 1), "b": Vector2i(2, 0), "kind": "open"},
	{"a": Vector2i(2, 1), "b": Vector2i(3, 1), "kind": "fan"},
	{"a": Vector2i(3, 1), "b": Vector2i(3, 2), "kind": "open"},
	{"a": Vector2i(3, 2), "b": Vector2i(2, 2), "kind": "lock"},
	{"a": Vector2i(2, 2), "b": Vector2i(2, 1), "kind": "drop"},
	{"a": Vector2i(1, 2), "b": Vector2i(0, 2), "kind": "drop"},
	{"a": Vector2i(1, 2), "b": Vector2i(1, 3), "kind": "fan"},
	{"a": Vector2i(1, 3), "b": Vector2i(0, 3), "kind": "fan"},
	{"a": Vector2i(1, 3), "b": Vector2i(1, 3), "kind": "lift"},
	{"a": Vector2i(1, 3), "b": Vector2i(1, 1), "kind": "drop"},
	{"a": Vector2i(1, 3), "b": Vector2i(1, 2), "kind": "open"},
	{"a": Vector2i(1, 3), "b": Vector2i(2, 3), "kind": "lock"},
	{"a": Vector2i(1, 2), "b": Vector2i(1, 2), "kind": "drop"},
	{"a": Vector2i(1, 2), "b": Vector2i(2, 2), "kind": "vane"},
	{"a": Vector2i(2, 3), "b": Vector2i(2, 2), "kind": "drop"},
	{"a": Vector2i(2, 2), "b": Vector2i(3, 2), "kind": "boss"},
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
