class_name Dungeon2Logic
extends RefCounted
## Dungeon 2 randomizer logic as data: rooms, gates, checks, and item ids.
##
## Rules come from docs/DUNGEON_2.md. Every check, including the mini-boss
## chest and the boss reward, is shuffleable. Reachability assumes worst-case
## small-key use. The Canopy Switch is not an item and never shuffles.
## Item ids are logic names, never ItemData.item_name.

const DUNGEON_ID := "dungeon_2"
const START_ROOM := "d2_entrance"
const BOSS_REWARD_CHECK := "d2_boss_heart"

const ITEM_SMALL_KEY := "small_key"
const ITEM_BOSS_KEY := "boss_key"
const ITEM_VINE_WHIP := "vine_whip"
const ITEM_DUNGEON_MAP := "dungeon_map"
const ITEM_WAYFINDER := "wayfinder"
const ITEM_EMBERSEED := "emberseed"
const ITEM_GALELEAF_FAN := "galeleaf_fan"
const ITEM_TIDE_PEARL := "tide_pearl"
const ITEM_THORNBLOOM_BOW := "thornbloom_bow"
const ITEM_HEART_CONTAINER := "heart_container"
const ITEM_FILLER := "filler"
const ITEM_CANOPY_SWITCH := "canopy_switch"

const C2_CHECKS: PackedStringArray = [
	"d2_c2_emberseed",
	"d2_c2_galeleaf",
	"d2_c2_tidepearl",
	"d2_c2_thornbloom",
]

const SWORD_ONLY_CHECKS: PackedStringArray = [
	"d2_guard_key1",
	"d2_map_dungeon_map",
	"d2_hub_optional",
	"d2_branch_optional",
]

const ROOMS: Array[Dictionary] = [
	{"id": "d2_entrance", "coord": Vector2i(1, 0), "name": "Entrance"},
	{"id": "d2_root_guard", "coord": Vector2i(0, 0), "name": "Root Guard"},
	{"id": "d2_map_alcove", "coord": Vector2i(-1, 0), "name": "Map Alcove"},
	{"id": "d2_branch_ledge", "coord": Vector2i(2, 0), "name": "Branch Ledge"},
	{"id": "d2_canopy_hub", "coord": Vector2i(1, 1), "name": "Canopy Hub"},
	{"id": "d2_west_walkway", "coord": Vector2i(0, 1), "name": "West Walkway"},
	{"id": "d2_miniboss", "coord": Vector2i(0, 2), "name": "Mini-boss Room"},
	{"id": "d2_swing_nook", "coord": Vector2i(-1, 1), "name": "Swing Nook"},
	{"id": "d2_upper_hall", "coord": Vector2i(1, 2), "name": "Upper Hall"},
	{"id": "d2_bridge_walk", "coord": Vector2i(2, 1), "name": "Bridge Walk"},
	{"id": "d2_wayfinder_perch", "coord": Vector2i(3, 1), "name": "Wayfinder Perch"},
	{"id": "d2_split_landing", "coord": Vector2i(2, 2), "name": "Split Landing"},
	{"id": "d2_boss_key_loft", "coord": Vector2i(2, 3), "name": "Boss Key Loft"},
	{"id": "d2_switch_bough", "coord": Vector2i(3, 2), "name": "Switch Bough"},
	{"id": "d2_crown_perch", "coord": Vector2i(3, 3), "name": "Crown Perch", "upper": true},
	{"id": "d2_high_bough", "coord": Vector2i(2, 3), "name": "High Bough", "upper": true},
	{"id": "d2_boss_antechamber", "coord": Vector2i(1, 3), "name": "Boss Antechamber"},
	{"id": "d2_boss_room", "coord": Vector2i(1, 4), "name": "Boss Room"},
]

## kind: open, lock, whip, boss, drop, ladder.
## whip needs the Vine Whip. ladder needs the Vine Whip. drop is one-way.
## boss needs the Boss Key and the Canopy Switch.
const GATES: Array[Dictionary] = [
	{"id": "d2_gate_map_guard", "from": "d2_map_alcove", "to": "d2_root_guard", "kind": "open"},
	{"id": "d2_gate_guard_entrance", "from": "d2_root_guard", "to": "d2_entrance", "kind": "open"},
	{"id": "d2_gate_entrance_branch", "from": "d2_entrance", "to": "d2_branch_ledge", "kind": "open"},
	{"id": "d2_gate_entrance_hub", "from": "d2_entrance", "to": "d2_canopy_hub", "kind": "open"},
	{"id": "d2_gate_guard_west", "from": "d2_root_guard", "to": "d2_west_walkway", "kind": "open"},
	{"id": "d2_gate_west_hub", "from": "d2_west_walkway", "to": "d2_canopy_hub", "kind": "open"},
	{"id": "d2_gate_west_swing", "from": "d2_west_walkway", "to": "d2_swing_nook", "kind": "whip"},
	{"id": "d2_lock_1", "from": "d2_west_walkway", "to": "d2_miniboss", "kind": "lock"},
	{"id": "d2_gate_hub_upper", "from": "d2_canopy_hub", "to": "d2_upper_hall", "kind": "open"},
	{"id": "d2_gate_upper_ante", "from": "d2_upper_hall", "to": "d2_boss_antechamber", "kind": "open"},
	{"id": "d2_gate_hub_bridge", "from": "d2_canopy_hub", "to": "d2_bridge_walk", "kind": "whip"},
	{"id": "d2_gate_bridge_wayfinder", "from": "d2_bridge_walk", "to": "d2_wayfinder_perch", "kind": "open"},
	{"id": "d2_gate_bridge_split", "from": "d2_bridge_walk", "to": "d2_split_landing", "kind": "open"},
	{"id": "d2_lock_2", "from": "d2_split_landing", "to": "d2_boss_key_loft", "kind": "lock"},
	{"id": "d2_lock_3", "from": "d2_split_landing", "to": "d2_switch_bough", "kind": "lock"},
	{"id": "d2_vine_slide", "from": "d2_boss_key_loft", "to": "d2_boss_antechamber", "kind": "drop"},
	{"id": "d2_ladder", "from": "d2_switch_bough", "to": "d2_crown_perch", "kind": "ladder"},
	{"id": "d2_gate_crown_high", "from": "d2_crown_perch", "to": "d2_high_bough", "kind": "whip"},
	{"id": "d2_boss_door", "from": "d2_boss_antechamber", "to": "d2_boss_room", "kind": "boss"},
]

## Required logic lists only each check's direct gate.
const CHECKS: Array[Dictionary] = [
	{"id": "d2_guard_key1", "room": "d2_root_guard", "vanilla": ITEM_SMALL_KEY, "requires_items": [], "placeable": true},
	{"id": "d2_map_dungeon_map", "room": "d2_map_alcove", "vanilla": ITEM_DUNGEON_MAP, "requires_items": [], "placeable": true},
	{"id": "d2_hub_optional", "room": "d2_canopy_hub", "vanilla": ITEM_FILLER, "requires_items": [], "placeable": true},
	{"id": "d2_branch_optional", "room": "d2_branch_ledge", "vanilla": ITEM_FILLER, "requires_items": [], "placeable": true},
	{"id": "d2_miniboss_vine_whip", "room": "d2_miniboss", "vanilla": ITEM_VINE_WHIP, "requires_items": [], "placeable": true},
	{"id": "d2_swingnook_key2", "room": "d2_swing_nook", "vanilla": ITEM_SMALL_KEY, "requires_items": [], "placeable": true},
	{"id": "d2_bridge_key3", "room": "d2_bridge_walk", "vanilla": ITEM_SMALL_KEY, "requires_items": [ITEM_VINE_WHIP], "placeable": true},
	{"id": "d2_wayfinder_wayfinder", "room": "d2_wayfinder_perch", "vanilla": ITEM_WAYFINDER, "requires_items": [], "placeable": true},
	{"id": "d2_branch_far_ledge", "room": "d2_branch_ledge", "vanilla": ITEM_FILLER, "requires_items": [ITEM_VINE_WHIP], "placeable": true},
	{"id": "d2_bosskey_boss_key", "room": "d2_boss_key_loft", "vanilla": ITEM_BOSS_KEY, "requires_items": [ITEM_VINE_WHIP], "placeable": true},
	{"id": "d2_highbough_bonus", "room": "d2_high_bough", "vanilla": ITEM_FILLER, "requires_items": [], "placeable": true},
	{"id": "d2_c2_emberseed", "room": "d2_map_alcove", "vanilla": ITEM_FILLER, "requires_items": [ITEM_EMBERSEED], "placeable": true},
	{"id": "d2_c2_galeleaf", "room": "d2_west_walkway", "vanilla": ITEM_FILLER, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d2_c2_tidepearl", "room": "d2_crown_perch", "vanilla": ITEM_FILLER, "requires_items": [ITEM_TIDE_PEARL], "placeable": true},
	{"id": "d2_c2_thornbloom", "room": "d2_high_bough", "vanilla": ITEM_FILLER, "requires_items": [ITEM_THORNBLOOM_BOW], "placeable": true},
	{"id": BOSS_REWARD_CHECK, "room": "d2_boss_room", "vanilla": ITEM_HEART_CONTAINER, "requires_items": [ITEM_VINE_WHIP], "placeable": true},
]


static func room_by_id(room_id: String) -> Dictionary:
	for room in ROOMS:
		if room["id"] == room_id:
			return room
	return {}


static func room_by_coord(coord: Vector2i) -> Dictionary:
	for room in ROOMS:
		if room["coord"] == coord and not room.get("upper", false):
			return room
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


static func placeable_check_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for check in CHECKS:
		if check.get("placeable", false):
			ids.append(check["id"])
	return ids


static func all_check_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for check in CHECKS:
		ids.append(check["id"])
	return ids


static func vanilla_placement() -> Dictionary:
	var placement := {}
	for check in CHECKS:
		if check.get("placeable", false):
			placement[check["id"]] = check["vanilla"]
	return placement


static func gate_is_one_way(gate: Dictionary) -> bool:
	return str(gate.get("kind", "")) == "drop"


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
