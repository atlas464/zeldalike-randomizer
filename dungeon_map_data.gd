class_name DungeonMapData
extends RefCounted
## Layout of Dungeon 1 for the pause-screen map, from docs/DUNGEON_1.md.
## Grid coords: x grows east, y grows north. Each room lists its map id (set
## the same id on the room scene's room_id), its name, and the chest ids it
## holds. The map reads this table; it never hardcodes rooms.

const DUNGEON_NAME := "Dungeon 1"

const ROOMS: Array[Dictionary] = [
	{"id": "d1_entrance", "coord": Vector2i(1, 0), "name": "Entrance", "chests": []},
	{"id": "d1_central_hub", "coord": Vector2i(1, 1), "name": "Central Hub", "chests": ["d1_hub_chest", "d1_hub_c2_whip"]},
	{"id": "d1_west_brazier", "coord": Vector2i(0, 1), "name": "West Brazier Room", "chests": []},
	{"id": "d1_west_key", "coord": Vector2i(0, 2), "name": "West Key Room", "chests": ["d1_west_key_chest", "d1_west_c2_fan"]},
	{"id": "d1_sw_alcove", "coord": Vector2i(0, 0), "name": "SW Alcove", "chests": ["d1_sw_alcove_chest"]},
	{"id": "d1_item_vault", "coord": Vector2i(1, 2), "name": "North Item Vault", "chests": ["d1_item_vault_chest"]},
	{"id": "d1_east_entry", "coord": Vector2i(2, 1), "name": "East Entry Hall", "chests": ["d1_east_entry_chest"]},
	{"id": "d1_miniboss", "coord": Vector2i(3, 1), "name": "Mini-boss Arena", "chests": ["d1_miniboss_chest"]},
	{"id": "d1_se_vault", "coord": Vector2i(3, 0), "name": "SE Optional Vault", "chests": ["d1_se_vault_chest"]},
	{"id": "d1_east_channel", "coord": Vector2i(3, 2), "name": "East Channel Room", "chests": []},
	{"id": "d1_boss_key", "coord": Vector2i(2, 2), "name": "Boss Key Vault", "chests": ["d1_boss_key_chest"]},
	{"id": "d1_boss_antechamber", "coord": Vector2i(1, 3), "name": "Boss Antechamber", "chests": []},
	{"id": "d1_boss_room", "coord": Vector2i(2, 3), "name": "Boss Room", "chests": ["d1_boss_heart"], "boss": true},
]

## Doorways between rooms, as pairs of grid coords. "kind" is one of
## open, lock (small key), fire (Emberseed gate), boss (boss door), drop (one-way).
const LINKS: Array[Dictionary] = [
	{"a": Vector2i(1, 0), "b": Vector2i(1, 1), "kind": "open"},
	{"a": Vector2i(1, 1), "b": Vector2i(0, 1), "kind": "open"},
	{"a": Vector2i(0, 1), "b": Vector2i(0, 0), "kind": "open"},
	{"a": Vector2i(0, 1), "b": Vector2i(0, 2), "kind": "open"},
	{"a": Vector2i(0, 2), "b": Vector2i(1, 2), "kind": "fire"},
	{"a": Vector2i(1, 1), "b": Vector2i(1, 2), "kind": "open"},
	{"a": Vector2i(1, 1), "b": Vector2i(2, 1), "kind": "lock"},
	{"a": Vector2i(2, 1), "b": Vector2i(3, 1), "kind": "fire"},
	{"a": Vector2i(3, 1), "b": Vector2i(3, 0), "kind": "open"},
	{"a": Vector2i(3, 1), "b": Vector2i(3, 2), "kind": "open"},
	{"a": Vector2i(3, 2), "b": Vector2i(2, 2), "kind": "lock"},
	{"a": Vector2i(2, 2), "b": Vector2i(1, 2), "kind": "drop"},
	{"a": Vector2i(2, 2), "b": Vector2i(2, 1), "kind": "drop"},
	{"a": Vector2i(1, 2), "b": Vector2i(1, 3), "kind": "fire"},
	{"a": Vector2i(1, 3), "b": Vector2i(2, 3), "kind": "boss"},
]


## Smallest and largest grid coords, for laying out the map.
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
		if room["coord"] == coord:
			return room
	return {}


## Every chest id in the dungeon (10 checks plus the boss reward).
static func all_chest_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for room in ROOMS:
		for id in room["chests"]:
			ids.append(id)
	return ids


## Chest ids in a room that have not been opened yet.
static func unopened_chests(room: Dictionary) -> PackedStringArray:
	var ids := PackedStringArray()
	for id in room.get("chests", []):
		if not Game.is_chest_opened(id):
			ids.append(id)
	return ids
