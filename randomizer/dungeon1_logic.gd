class_name Dungeon1Logic
extends RefCounted
## Dungeon 1 randomizer logic as data: rooms, gates, checks, and item ids.
##
## Layout matches dungeon_map_data.gd (coords, chest ids, link kinds). Rules
## come from docs/DUNGEON_1.md, section "Randomizer logic and check pool".
## Gameplay code does not read this table; a shuffler or the seed validator
## does. Item ids are logic names, never ItemData.item_name.
##
## The check-pool "Required logic" column is the vanilla critical path. The
## search walks the room graph: Item Key Room and Wayfinder Grove need the
## Emberseed, and Lock 1 only when the Emberseed itself sits behind Lock 1.

const DUNGEON_ID := "dungeon_1"
const START_ROOM := "d1_entrance"
const BOSS_REWARD_CHECK := "d1_boss_reward"

## Logic item ids. Small keys are interchangeable; Key 1 and Key 2 are the
## same id. Filler covers optional chests, currency, and other non-logic items.
const ITEM_SMALL_KEY := "small_key"
const ITEM_BOSS_KEY := "boss_key"
const ITEM_EMBERSEED := "emberseed"
const ITEM_DUNGEON_MAP := "dungeon_map"
const ITEM_WAYFINDER := "wayfinder"
const ITEM_BURROW_FORM := "burrow_form"
const ITEM_GALELEAF_FAN := "galeleaf_fan"
const ITEM_VINE_WHIP := "vine_whip"
const ITEM_HEART_CONTAINER := "heart_container"
const ITEM_FILLER := "filler"

## Later Wildroot items that open the C2 checks. Never required to beat
## Dungeon 1 (C2).
const LATER_ITEMS: PackedStringArray = [
	ITEM_BURROW_FORM,
	ITEM_GALELEAF_FAN,
	ITEM_VINE_WHIP,
]

## Checks a local key shuffle may use for Key 1 (sword-only).
const SWORD_ONLY_CHECKS: PackedStringArray = [
	"d1_guard_key1",
	"d1_map_dungeon_map",
	"d1_hub_optional",
]

## Checks reachable before Lock 2 on the vanilla critical path. Key 2 may
## sit in any of these under local key shuffle.
const PRE_LOCK_2_CHECKS: PackedStringArray = [
	"d1_guard_key1",
	"d1_map_dungeon_map",
	"d1_hub_optional",
	"d1_miniboss_emberseed",
	"d1_itemkey_key2",
	"d1_wayfinder_wayfinder",
]

const C2_CHECKS: PackedStringArray = [
	"d1_c2_burrow",
	"d1_c2_galeleaf",
	"d1_c2_vinewhip",
]

## Rooms on the Dungeon 1 grid. "id" matches room.gd room_id.
const ROOMS: Array[Dictionary] = [
	{"id": "d1_entrance", "coord": Vector2i(1, 0), "name": "Entrance"},
	{"id": "d1_guard_room", "coord": Vector2i(0, 0), "name": "Guard Room"},
	{"id": "d1_map_alcove", "coord": Vector2i(-1, 0), "name": "Map Alcove"},
	{"id": "d1_central_hub", "coord": Vector2i(1, 1), "name": "Central Hub"},
	{"id": "d1_west_hall", "coord": Vector2i(0, 1), "name": "West Hall"},
	{"id": "d1_miniboss", "coord": Vector2i(0, 2), "name": "Mini-boss Room"},
	{"id": "d1_item_key_room", "coord": Vector2i(-1, 1), "name": "Item Key Room"},
	{"id": "d1_vine_gate", "coord": Vector2i(2, 0), "name": "Vine Gate"},
	{"id": "d1_brazier_hall", "coord": Vector2i(2, 1), "name": "Brazier Hall"},
	{"id": "d1_wayfinder_grove", "coord": Vector2i(3, 1), "name": "Wayfinder Grove"},
	{"id": "d1_boss_key_room", "coord": Vector2i(2, 2), "name": "Boss Key Room"},
	{"id": "d1_boss_antechamber", "coord": Vector2i(1, 2), "name": "Boss Antechamber"},
	{"id": "d1_boss_room", "coord": Vector2i(1, 3), "name": "Boss Room"},
]

## Gates between rooms. "kind" matches dungeon_map_data.gd LINKS:
## open, lock (small key), fire (Emberseed), boss (Boss Key), drop (one-way).
## For drop, "from" is the high side and "to" is the landing. Other kinds
## are two-way. Lock ids match the door_id values in the room scenes.
const GATES: Array[Dictionary] = [
	{"id": "d1_gate_alcove_guard", "from": "d1_map_alcove", "to": "d1_guard_room", "kind": "open"},
	{"id": "d1_gate_guard_entrance", "from": "d1_guard_room", "to": "d1_entrance", "kind": "open"},
	{"id": "d1_gate_entrance_vine", "from": "d1_entrance", "to": "d1_vine_gate", "kind": "open"},
	{"id": "d1_gate_entrance_hub", "from": "d1_entrance", "to": "d1_central_hub", "kind": "open"},
	{"id": "d1_gate_itemkey_west", "from": "d1_item_key_room", "to": "d1_west_hall", "kind": "fire"},
	{"id": "d1_gate_west_hub", "from": "d1_west_hall", "to": "d1_central_hub", "kind": "open"},
	{"id": "d1_lock_1", "from": "d1_west_hall", "to": "d1_miniboss", "kind": "lock"},
	{"id": "d1_gate_hub_antechamber", "from": "d1_central_hub", "to": "d1_boss_antechamber", "kind": "open"},
	{"id": "d1_boss_door", "from": "d1_boss_antechamber", "to": "d1_boss_room", "kind": "boss"},
	{"id": "d1_gate_vine_brazier", "from": "d1_vine_gate", "to": "d1_brazier_hall", "kind": "fire"},
	{"id": "d1_gate_brazier_wayfinder", "from": "d1_brazier_hall", "to": "d1_wayfinder_grove", "kind": "open"},
	{"id": "d1_lock_2", "from": "d1_brazier_hall", "to": "d1_boss_key_room", "kind": "lock"},
	{"id": "d1_ledge_drop", "from": "d1_boss_key_room", "to": "d1_boss_antechamber", "kind": "drop"},
]

## Placeable checks (10) plus the boss reward. "requires_items" are extra
## needs after the room is reached. Mini-boss and boss fights need the sword
## (always owned) and, for the boss, the Emberseed. C2 checks need later items.
const CHECKS: Array[Dictionary] = [
	{
		"id": "d1_guard_key1",
		"room": "d1_guard_room",
		"vanilla": ITEM_SMALL_KEY,
		"requires_items": [],
		"placeable": true,
	},
	{
		"id": "d1_map_dungeon_map",
		"room": "d1_map_alcove",
		"vanilla": ITEM_DUNGEON_MAP,
		"requires_items": [],
		"placeable": true,
	},
	{
		"id": "d1_hub_optional",
		"room": "d1_central_hub",
		"vanilla": ITEM_FILLER,
		"requires_items": [],
		"placeable": true,
	},
	{
		"id": "d1_miniboss_emberseed",
		"room": "d1_miniboss",
		"vanilla": ITEM_EMBERSEED,
		"requires_items": [],
		"placeable": true,
	},
	{
		"id": "d1_itemkey_key2",
		"room": "d1_item_key_room",
		"vanilla": ITEM_SMALL_KEY,
		"requires_items": [],
		"placeable": true,
	},
	{
		"id": "d1_wayfinder_wayfinder",
		"room": "d1_wayfinder_grove",
		"vanilla": ITEM_WAYFINDER,
		"requires_items": [],
		"placeable": true,
	},
	{
		"id": "d1_bosskey_boss_key",
		"room": "d1_boss_key_room",
		"vanilla": ITEM_BOSS_KEY,
		"requires_items": [],
		"placeable": true,
	},
	{
		"id": "d1_c2_burrow",
		"room": "d1_map_alcove",
		"vanilla": ITEM_FILLER,
		"requires_items": [ITEM_BURROW_FORM],
		"placeable": true,
	},
	{
		"id": "d1_c2_galeleaf",
		"room": "d1_west_hall",
		"vanilla": ITEM_FILLER,
		"requires_items": [ITEM_GALELEAF_FAN],
		"placeable": true,
	},
	{
		"id": "d1_c2_vinewhip",
		"room": "d1_boss_antechamber",
		"vanilla": ITEM_FILLER,
		"requires_items": [ITEM_VINE_WHIP],
		"placeable": true,
	},
	{
		"id": BOSS_REWARD_CHECK,
		"room": "d1_boss_room",
		"vanilla": ITEM_HEART_CONTAINER,
		"requires_items": [ITEM_EMBERSEED],
		"placeable": false,
	},
]


static func room_by_id(room_id: String) -> Dictionary:
	for room in ROOMS:
		if room["id"] == room_id:
			return room
	return {}


static func room_by_coord(coord: Vector2i) -> Dictionary:
	for room in ROOMS:
		if room["coord"] == coord:
			return room
	return {}


static func check_by_id(check_id: String) -> Dictionary:
	for check in CHECKS:
		if check["id"] == check_id:
			return check
	return {}


static func gate_by_id(gate_id: String) -> Dictionary:
	for gate in GATES:
		if gate["id"] == gate_id:
			return gate
	return {}


## The 10 placeable check ids, in CHECKS order.
static func placeable_check_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for check in CHECKS:
		if check.get("placeable", false):
			ids.append(check["id"])
	return ids


## Every check id, including the boss reward.
static func all_check_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for check in CHECKS:
		ids.append(check["id"])
	return ids


## Seed-zero placement: check id -> logic item id. Boss reward is omitted
## because it is not shuffled.
static func vanilla_placement() -> Dictionary:
	var placement := {}
	for check in CHECKS:
		if check.get("placeable", false):
			placement[check["id"]] = check["vanilla"]
	return placement


## True when this gate can be walked from -> to with no extra state.
static func gate_is_one_way(gate: Dictionary) -> bool:
	return str(gate.get("kind", "")) == "drop"


## Neighbour rooms reachable from room_id, ignoring gate requirements.
## One-way drops are listed only from the high side.
static func linked_gates(room_id: String) -> Array[Dictionary]:
	var linked: Array[Dictionary] = []
	for gate in GATES:
		var from_id := str(gate["from"])
		var to_id := str(gate["to"])
		if from_id == room_id:
			linked.append(gate)
		elif to_id == room_id and not gate_is_one_way(gate):
			linked.append(gate)
	return linked


static func other_room(gate: Dictionary, room_id: String) -> String:
	if str(gate["from"]) == room_id:
		return str(gate["to"])
	return str(gate["from"])
