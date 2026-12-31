class_name Dungeon2Logic
extends RefCounted
## Dungeon 2 randomizer logic as data: rooms, gates, checks, and item ids.
##
## Layout matches dungeon2_map_data.gd. Rules come from docs/DUNGEON_2.md.
## Every check, including the boss reward, is shuffleable. Reachability
## assumes worst-case small-key use. The Counterweight Switch is not an item
## and never shuffles. Item ids are logic names, never ItemData.item_name.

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

const LATER_ITEMS: PackedStringArray = [
	ITEM_EMBERSEED,
	ITEM_GALELEAF_FAN,
]

const C2_CHECKS: PackedStringArray = [
	"d2_west_c2_ember",
	"d2_2f_landing_c2_fan",
]

const SWORD_ONLY_CHECKS: PackedStringArray = [
	"d2_hub_chest",
	"d2_sw_nook_chest",
	"d2_se_key_chest",
	"d2_east_ascent_chest",
]

const ROOMS: Array[Dictionary] = [
	{"id": "d2_entrance", "coord": Vector2i(1, 0), "name": "Entrance"},
	{"id": "d2_hub", "coord": Vector2i(1, 1), "name": "Central Hub"},
	{"id": "d2_west_pit", "coord": Vector2i(0, 1), "name": "West Pit Hall"},
	{"id": "d2_nw_ledge", "coord": Vector2i(0, 2), "name": "Northwest Ledge"},
	{"id": "d2_sw_nook", "coord": Vector2i(0, 0), "name": "Southwest Nook"},
	{"id": "d2_east_ascent", "coord": Vector2i(2, 1), "name": "East Ascent Hall"},
	{"id": "d2_se_key", "coord": Vector2i(2, 0), "name": "Southeast Key Room"},
	{"id": "d2_far_east", "coord": Vector2i(3, 1), "name": "Far East Cache"},
	{"id": "d2_miniboss", "coord": Vector2i(1, 2), "name": "Mini-boss Arena"},
	{"id": "d2_boss_antechamber", "coord": Vector2i(2, 2), "name": "Boss Antechamber"},
	{"id": "d2_boss_room", "coord": Vector2i(2, 3), "name": "Boss Room"},
	{"id": "d2_2f_landing", "coord": Vector2i(2, 1), "name": "Split Landing", "upper": true},
	{"id": "d2_item_chamber", "coord": Vector2i(1, 1), "name": "Item Chamber", "upper": true},
	{"id": "d2_west_drop", "coord": Vector2i(0, 1), "name": "West Drop Room", "upper": true},
	{"id": "d2_counterweight", "coord": Vector2i(2, 2), "name": "Counterweight Room", "upper": true},
	{"id": "d2_boss_key", "coord": Vector2i(1, 2), "name": "Boss Key Perch", "upper": true},
]

## kind: open, lock, whip, switch_whip, boss, drop.
## whip needs the Vine Whip. switch_whip needs the Counterweight and Vine Whip.
## drop is one-way. boss needs the Boss Key.
const GATES: Array[Dictionary] = [
	{"id": "d2_gate_entrance_hub", "from": "d2_entrance", "to": "d2_hub", "kind": "open"},
	{"id": "d2_gate_hub_west", "from": "d2_hub", "to": "d2_west_pit", "kind": "open"},
	{"id": "d2_gate_west_nook", "from": "d2_west_pit", "to": "d2_sw_nook", "kind": "open"},
	{"id": "d2_gate_west_ledge", "from": "d2_west_pit", "to": "d2_nw_ledge", "kind": "whip"},
	{"id": "d2_gate_hub_east", "from": "d2_hub", "to": "d2_east_ascent", "kind": "open"},
	{"id": "d2_gate_east_key", "from": "d2_east_ascent", "to": "d2_se_key", "kind": "open"},
	{"id": "d2_gate_east_far", "from": "d2_east_ascent", "to": "d2_far_east", "kind": "whip"},
	{"id": "d2_gate_hub_miniboss", "from": "d2_hub", "to": "d2_miniboss", "kind": "switch_whip"},
	{"id": "d2_gate_miniboss_ante", "from": "d2_miniboss", "to": "d2_boss_antechamber", "kind": "open"},
	{"id": "d2_shortcut_ante", "from": "d2_boss_antechamber", "to": "d2_east_ascent", "kind": "drop"},
	{"id": "d2_boss_door", "from": "d2_boss_antechamber", "to": "d2_boss_room", "kind": "boss"},
	{"id": "d2_lock_1", "from": "d2_east_ascent", "to": "d2_2f_landing", "kind": "lock"},
	{"id": "d2_lock_2", "from": "d2_2f_landing", "to": "d2_item_chamber", "kind": "lock"},
	{"id": "d2_lock_3", "from": "d2_2f_landing", "to": "d2_counterweight", "kind": "lock"},
	{"id": "d2_gate_item_west", "from": "d2_item_chamber", "to": "d2_west_drop", "kind": "whip"},
	{"id": "d2_gate_switch_key", "from": "d2_counterweight", "to": "d2_boss_key", "kind": "whip"},
	{"id": "d2_drop_item_hub", "from": "d2_item_chamber", "to": "d2_hub", "kind": "drop"},
	{"id": "d2_drop_west", "from": "d2_west_drop", "to": "d2_west_pit", "kind": "drop"},
	{"id": "d2_drop_boss_key", "from": "d2_boss_key", "to": "d2_miniboss", "kind": "drop"},
]

## Required logic lists only each check's direct gate.
const CHECKS: Array[Dictionary] = [
	{"id": "d2_hub_chest", "room": "d2_hub", "vanilla": ITEM_DUNGEON_MAP, "requires_items": [], "placeable": true},
	{"id": "d2_west_c2_ember", "room": "d2_west_pit", "vanilla": ITEM_FILLER, "requires_items": [ITEM_EMBERSEED], "placeable": true},
	{"id": "d2_sw_nook_chest", "room": "d2_sw_nook", "vanilla": ITEM_WAYFINDER, "requires_items": [], "placeable": true},
	{"id": "d2_se_key_chest", "room": "d2_se_key", "vanilla": ITEM_SMALL_KEY, "requires_items": [], "placeable": true},
	{"id": "d2_east_ascent_chest", "room": "d2_east_ascent", "vanilla": ITEM_SMALL_KEY, "requires_items": [], "placeable": true},
	{"id": "d2_nw_ledge_chest", "room": "d2_nw_ledge", "vanilla": ITEM_FILLER, "requires_items": [ITEM_VINE_WHIP], "placeable": true},
	{"id": "d2_far_east_chest", "room": "d2_far_east", "vanilla": ITEM_FILLER, "requires_items": [ITEM_VINE_WHIP], "placeable": true},
	{"id": "d2_2f_landing_chest", "room": "d2_2f_landing", "vanilla": ITEM_SMALL_KEY, "requires_items": [], "placeable": true},
	{"id": "d2_2f_landing_c2_fan", "room": "d2_2f_landing", "vanilla": ITEM_FILLER, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d2_item_chamber_chest", "room": "d2_item_chamber", "vanilla": ITEM_VINE_WHIP, "requires_items": [], "placeable": true},
	{"id": "d2_miniboss_chest", "room": "d2_miniboss", "vanilla": ITEM_FILLER, "requires_items": [ITEM_VINE_WHIP, ITEM_CANOPY_SWITCH], "placeable": true},
	{"id": "d2_boss_key_chest", "room": "d2_boss_key", "vanilla": ITEM_BOSS_KEY, "requires_items": [ITEM_VINE_WHIP], "placeable": true},
	{"id": BOSS_REWARD_CHECK, "room": "d2_boss_room", "vanilla": ITEM_HEART_CONTAINER, "requires_items": [ITEM_VINE_WHIP, ITEM_CANOPY_SWITCH], "placeable": true},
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
