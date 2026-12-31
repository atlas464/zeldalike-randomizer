class_name Dungeon1Logic
extends RefCounted
## Dungeon 1 randomizer logic as data: rooms, gates, checks, and item ids.
##
## Layout matches dungeon_map_data.gd (coords, chest ids, link kinds). Rules
## come from docs/DUNGEON_1.md. Every check, including the boss reward, is
## shuffleable. Reachability assumes worst-case small-key use. Required logic
## lists only each check's direct gate. Item ids are logic names, never
## ItemData.item_name.

const DUNGEON_ID := "dungeon_1"
const START_ROOM := "d1_entrance"
const BOSS_REWARD_CHECK := "d1_boss_heart"

## Logic item ids. Small keys are interchangeable. Filler covers optional
## chests, currency, and other non-logic items.
const ITEM_SMALL_KEY := "small_key"
const ITEM_BOSS_KEY := "boss_key"
const ITEM_EMBERSEED := "emberseed"
const ITEM_DUNGEON_MAP := "dungeon_map"
const ITEM_WAYFINDER := "wayfinder"
const ITEM_GALELEAF_FAN := "galeleaf_fan"
const ITEM_VINE_WHIP := "vine_whip"
const ITEM_HEART_CONTAINER := "heart_container"
const ITEM_FILLER := "filler"

## Later items that open the C2 checks. Never required to beat Dungeon 1 (C2).
const LATER_ITEMS: PackedStringArray = [
	ITEM_GALELEAF_FAN,
	ITEM_VINE_WHIP,
]

## Checks reachable with the sword and no small keys.
const SWORD_ONLY_CHECKS: PackedStringArray = [
	"d1_hub_chest",
	"d1_sw_alcove_chest",
	"d1_west_key_chest",
	"d1_item_vault_chest",
]

const C2_CHECKS: PackedStringArray = [
	"d1_hub_c2_whip",
	"d1_west_c2_fan",
]

## Rooms on the Dungeon 1 grid. "id" matches room.gd room_id.
const ROOMS: Array[Dictionary] = [
	{"id": "d1_entrance", "coord": Vector2i(1, 0), "name": "Entrance"},
	{"id": "d1_central_hub", "coord": Vector2i(1, 1), "name": "Central Hub"},
	{"id": "d1_west_brazier", "coord": Vector2i(0, 1), "name": "West Brazier Room"},
	{"id": "d1_west_key", "coord": Vector2i(0, 2), "name": "West Key Room"},
	{"id": "d1_sw_alcove", "coord": Vector2i(0, 0), "name": "SW Alcove"},
	{"id": "d1_item_vault", "coord": Vector2i(1, 2), "name": "North Item Vault"},
	{"id": "d1_east_entry", "coord": Vector2i(2, 1), "name": "East Entry Hall"},
	{"id": "d1_miniboss", "coord": Vector2i(3, 1), "name": "Mini-boss Arena"},
	{"id": "d1_se_vault", "coord": Vector2i(3, 0), "name": "SE Optional Vault"},
	{"id": "d1_east_channel", "coord": Vector2i(3, 2), "name": "East Channel Room"},
	{"id": "d1_boss_key", "coord": Vector2i(2, 2), "name": "Boss Key Vault"},
	{"id": "d1_boss_antechamber", "coord": Vector2i(1, 3), "name": "Boss Antechamber"},
	{"id": "d1_boss_room", "coord": Vector2i(2, 3), "name": "Boss Room"},
]

## Gates between rooms. "kind" matches dungeon_map_data.gd LINKS:
## open, lock (small key), fire (Emberseed), boss (Boss Key), drop (one-way).
## For drop, "from" is the high side and "to" is the landing. Other kinds
## are two-way. Lock ids match the door_id values in the room scenes.
const GATES: Array[Dictionary] = [
	{"id": "d1_gate_entrance_hub", "from": "d1_entrance", "to": "d1_central_hub", "kind": "open"},
	{"id": "d1_gate_hub_west", "from": "d1_central_hub", "to": "d1_west_brazier", "kind": "open"},
	{"id": "d1_gate_west_alcove", "from": "d1_west_brazier", "to": "d1_sw_alcove", "kind": "open"},
	{"id": "d1_gate_west_key", "from": "d1_west_brazier", "to": "d1_west_key", "kind": "open"},
	{"id": "d1_gate_key_vault", "from": "d1_west_key", "to": "d1_item_vault", "kind": "fire"},
	{"id": "d1_gate_hub_vault", "from": "d1_central_hub", "to": "d1_item_vault", "kind": "open"},
	{"id": "d1_lock_1", "from": "d1_central_hub", "to": "d1_east_entry", "kind": "lock"},
	{"id": "d1_gate_east_miniboss", "from": "d1_east_entry", "to": "d1_miniboss", "kind": "fire"},
	{"id": "d1_gate_miniboss_se", "from": "d1_miniboss", "to": "d1_se_vault", "kind": "open"},
	{"id": "d1_gate_miniboss_channel", "from": "d1_miniboss", "to": "d1_east_channel", "kind": "open"},
	{"id": "d1_lock_2", "from": "d1_east_channel", "to": "d1_boss_key", "kind": "lock"},
	{"id": "d1_ledge_drop", "from": "d1_boss_key", "to": "d1_item_vault", "kind": "drop"},
	{"id": "d1_shortcut_vault", "from": "d1_boss_key", "to": "d1_east_entry", "kind": "drop"},
	{"id": "d1_gate_vault_antechamber", "from": "d1_item_vault", "to": "d1_boss_antechamber", "kind": "fire"},
	{"id": "d1_boss_door", "from": "d1_boss_antechamber", "to": "d1_boss_room", "kind": "boss"},
]

## Required logic lists only each check's direct gate. Lock gates are walked
## on the room graph. Every check is shuffleable, including the boss reward.
const CHECKS: Array[Dictionary] = [
	{
		"id": "d1_hub_chest",
		"room": "d1_central_hub",
		"vanilla": ITEM_DUNGEON_MAP,
		"requires_items": [],
		"placeable": true,
	},
	{
		"id": "d1_hub_c2_whip",
		"room": "d1_central_hub",
		"vanilla": ITEM_FILLER,
		"requires_items": [ITEM_VINE_WHIP],
		"placeable": true,
	},
	{
		"id": "d1_sw_alcove_chest",
		"room": "d1_sw_alcove",
		"vanilla": ITEM_WAYFINDER,
		"requires_items": [],
		"placeable": true,
	},
	{
		"id": "d1_west_key_chest",
		"room": "d1_west_key",
		"vanilla": ITEM_SMALL_KEY,
		"requires_items": [],
		"placeable": true,
	},
	{
		"id": "d1_west_c2_fan",
		"room": "d1_west_key",
		"vanilla": ITEM_FILLER,
		"requires_items": [ITEM_GALELEAF_FAN],
		"placeable": true,
	},
	{
		"id": "d1_item_vault_chest",
		"room": "d1_item_vault",
		"vanilla": ITEM_EMBERSEED,
		"requires_items": [],
		"placeable": true,
	},
	{
		"id": "d1_east_entry_chest",
		"room": "d1_east_entry",
		"vanilla": ITEM_SMALL_KEY,
		"requires_items": [],
		"placeable": true,
	},
	{
		"id": "d1_miniboss_chest",
		"room": "d1_miniboss",
		"vanilla": ITEM_FILLER,
		"requires_items": [ITEM_EMBERSEED],
		"placeable": true,
	},
	{
		"id": "d1_se_vault_chest",
		"room": "d1_se_vault",
		"vanilla": ITEM_FILLER,
		"requires_items": [ITEM_EMBERSEED],
		"placeable": true,
	},
	{
		"id": "d1_boss_key_chest",
		"room": "d1_boss_key",
		"vanilla": ITEM_BOSS_KEY,
		"requires_items": [ITEM_EMBERSEED],
		"placeable": true,
	},
	{
		"id": BOSS_REWARD_CHECK,
		"room": "d1_boss_room",
		"vanilla": ITEM_HEART_CONTAINER,
		"requires_items": [ITEM_EMBERSEED],
		"placeable": true,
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


## Every shuffleable check id, including the boss reward.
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


## Seed-zero placement: check id -> logic item id.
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
