class_name Dungeon3Logic
extends RefCounted
## Dungeon 3 layout logic as data: rooms, gates, checks, and item ids.
##
## Rules come from docs/DUNGEON_3.md. The vanilla layout is the design target.
## Shuffle seed-checking rules are on hold. The Gale Switch and Vane Wheel
## are not items and never shuffle. Item ids are logic names, never ItemData.item_name.

const DUNGEON_ID := "dungeon_3"
const START_ROOM := "d3_entrance"
const BOSS_REWARD_CHECK := "d3_boss_heart"

const ITEM_SMALL_KEY := "small_key"
const ITEM_BOSS_KEY := "boss_key"
const ITEM_GALELEAF_FAN := "galeleaf_fan"
const ITEM_DUNGEON_MAP := "dungeon_map"
const ITEM_WAYFINDER := "wayfinder"
const ITEM_EMBERSEED := "emberseed"
const ITEM_VINE_WHIP := "vine_whip"
const ITEM_TIDE_PEARL := "tide_pearl"
const ITEM_THORNBLOOM_BOW := "thornbloom_bow"
const ITEM_HEART_CONTAINER := "heart_container"
const ITEM_FILLER := "filler"
const ITEM_GALE_SWITCH := "gale_switch"
const ITEM_VANE_WHEEL := "vane_wheel"

const C2_CHECKS: PackedStringArray = [
	"d3_c2_emberseed",
	"d3_c2_vinewhip",
	"d3_c2_tidepearl",
	"d3_c2_thornbloom",
]

const ROOMS: Array[Dictionary] = [
	{"id": "d3_entrance", "coord": Vector2i(1, 0), "name": "Entrance"},
	{"id": "d3_guard_court", "coord": Vector2i(0, 0), "name": "Guard Court"},
	{"id": "d3_map_alcove", "coord": Vector2i(-1, 0), "name": "Map Alcove"},
	{"id": "d3_wheel_terrace", "coord": Vector2i(2, 0), "name": "Wheel Terrace"},
	{"id": "d3_gale_hub", "coord": Vector2i(1, 1), "name": "Gale Hub"},
	{"id": "d3_west_gallery", "coord": Vector2i(0, 1), "name": "West Gallery"},
	{"id": "d3_miniboss", "coord": Vector2i(0, 2), "name": "Mini-boss Room"},
	{"id": "d3_wheel_nook", "coord": Vector2i(-1, 1), "name": "Wheel Nook"},
	{"id": "d3_vane_chamber", "coord": Vector2i(1, 2), "name": "Vane Chamber"},
	{"id": "d3_sail_walk", "coord": Vector2i(2, 1), "name": "Sail Walk"},
	{"id": "d3_wayfinder_loft", "coord": Vector2i(3, 1), "name": "Wayfinder Loft"},
	{"id": "d3_block_yard", "coord": Vector2i(4, 1), "name": "Block Yard"},
	{"id": "d3_split_court", "coord": Vector2i(2, 2), "name": "Split Court"},
	{"id": "d3_boss_key_loft", "coord": Vector2i(2, 3), "name": "Boss Key Loft"},
	{"id": "d3_switch_terrace", "coord": Vector2i(3, 2), "name": "Switch Terrace"},
	{"id": "d3_lookout", "coord": Vector2i(4, 2), "name": "Lookout"},
	{"id": "d3_west_loft", "coord": Vector2i(0, 3), "name": "West Loft"},
	{"id": "d3_high_terrace", "coord": Vector2i(3, 3), "name": "High Terrace", "upper": true},
	{"id": "d3_cloud_loft", "coord": Vector2i(4, 3), "name": "Cloud Loft", "upper": true},
	{"id": "d3_spire_loft", "coord": Vector2i(2, 3), "name": "Spire Loft", "upper": true},
	{"id": "d3_boss_antechamber", "coord": Vector2i(1, 3), "name": "Boss Antechamber"},
	{"id": "d3_boss_room", "coord": Vector2i(1, 4), "name": "Boss Room"},
]

## kind: open, lock, fan, lift, boss.
const GATES: Array[Dictionary] = [
	{"id": "d3_gate_map_guard", "from": "d3_map_alcove", "to": "d3_guard_court", "kind": "open"},
	{"id": "d3_gate_guard_entrance", "from": "d3_guard_court", "to": "d3_entrance", "kind": "open"},
	{"id": "d3_gate_entrance_wheel", "from": "d3_entrance", "to": "d3_wheel_terrace", "kind": "open"},
	{"id": "d3_gate_entrance_hub", "from": "d3_entrance", "to": "d3_gale_hub", "kind": "open"},
	{"id": "d3_gate_guard_west", "from": "d3_guard_court", "to": "d3_west_gallery", "kind": "open"},
	{"id": "d3_gate_west_hub", "from": "d3_west_gallery", "to": "d3_gale_hub", "kind": "open"},
	{"id": "d3_gate_west_nook", "from": "d3_west_gallery", "to": "d3_wheel_nook", "kind": "fan"},
	{"id": "d3_lock_1", "from": "d3_west_gallery", "to": "d3_miniboss", "kind": "lock"},
	{"id": "d3_gate_hub_sail", "from": "d3_gale_hub", "to": "d3_sail_walk", "kind": "fan"},
	{"id": "d3_gate_sail_wayfinder", "from": "d3_sail_walk", "to": "d3_wayfinder_loft", "kind": "open"},
	{"id": "d3_gate_wayfinder_yard", "from": "d3_wayfinder_loft", "to": "d3_block_yard", "kind": "fan"},
	{"id": "d3_gate_sail_split", "from": "d3_sail_walk", "to": "d3_split_court", "kind": "open"},
	{"id": "d3_lock_2", "from": "d3_split_court", "to": "d3_boss_key_loft", "kind": "lock"},
	{"id": "d3_lock_3", "from": "d3_split_court", "to": "d3_switch_terrace", "kind": "lock"},
	{"id": "d3_gate_switch_lookout", "from": "d3_switch_terrace", "to": "d3_lookout", "kind": "open"},
	{"id": "d3_gate_split_vane", "from": "d3_split_court", "to": "d3_vane_chamber", "kind": "fan"},
	{"id": "d3_gate_vane_ante", "from": "d3_vane_chamber", "to": "d3_boss_antechamber", "kind": "open"},
	{"id": "d3_gate_ante_west", "from": "d3_boss_antechamber", "to": "d3_west_loft", "kind": "open"},
	{"id": "d3_lift_high", "from": "d3_switch_terrace", "to": "d3_high_terrace", "kind": "lift"},
	{"id": "d3_gate_high_cloud", "from": "d3_high_terrace", "to": "d3_cloud_loft", "kind": "open"},
	{"id": "d3_lift_spire", "from": "d3_boss_key_loft", "to": "d3_spire_loft", "kind": "lift"},
	{"id": "d3_boss_door", "from": "d3_boss_antechamber", "to": "d3_boss_room", "kind": "boss"},
]

const CHECKS: Array[Dictionary] = [
	{"id": "d3_guard_key1", "room": "d3_guard_court", "vanilla": ITEM_SMALL_KEY, "requires_items": [], "placeable": true},
	{"id": "d3_map_dungeon_map", "room": "d3_map_alcove", "vanilla": ITEM_DUNGEON_MAP, "requires_items": [], "placeable": true},
	{"id": "d3_wheel_optional", "room": "d3_wheel_terrace", "vanilla": ITEM_FILLER, "requires_items": [], "placeable": true},
	{"id": "d3_miniboss_galeleaf_fan", "room": "d3_miniboss", "vanilla": ITEM_GALELEAF_FAN, "requires_items": [], "placeable": true},
	{"id": "d3_wheelnook_key2", "room": "d3_wheel_nook", "vanilla": ITEM_SMALL_KEY, "requires_items": [], "placeable": true},
	{"id": "d3_sail_key3", "room": "d3_sail_walk", "vanilla": ITEM_SMALL_KEY, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d3_blockyard_bonus", "room": "d3_block_yard", "vanilla": ITEM_FILLER, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d3_wayfinder_wayfinder", "room": "d3_wayfinder_loft", "vanilla": ITEM_WAYFINDER, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d3_wheel_far_side", "room": "d3_wheel_terrace", "vanilla": ITEM_FILLER, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d3_bosskey_boss_key", "room": "d3_boss_key_loft", "vanilla": ITEM_BOSS_KEY, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d3_lookout_bonus", "room": "d3_lookout", "vanilla": ITEM_FILLER, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d3_vane_bonus", "room": "d3_vane_chamber", "vanilla": ITEM_FILLER, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d3_high_bonus", "room": "d3_high_terrace", "vanilla": ITEM_FILLER, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d3_c2_emberseed", "room": "d3_map_alcove", "vanilla": ITEM_FILLER, "requires_items": [ITEM_EMBERSEED], "placeable": true},
	{"id": "d3_c2_vinewhip", "room": "d3_wheel_terrace", "vanilla": ITEM_FILLER, "requires_items": [ITEM_VINE_WHIP], "placeable": true},
	{"id": "d3_c2_tidepearl", "room": "d3_cloud_loft", "vanilla": ITEM_FILLER, "requires_items": [ITEM_TIDE_PEARL], "placeable": true},
	{"id": "d3_c2_thornbloom", "room": "d3_spire_loft", "vanilla": ITEM_FILLER, "requires_items": [ITEM_THORNBLOOM_BOW], "placeable": true},
	{"id": BOSS_REWARD_CHECK, "room": "d3_boss_room", "vanilla": ITEM_HEART_CONTAINER, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
]


static func room_by_id(room_id: String) -> Dictionary:
	for room in ROOMS:
		if room["id"] == room_id:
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


static func linked_gates(room_id: String) -> Array[Dictionary]:
	var linked: Array[Dictionary] = []
	for gate in GATES:
		if str(gate["from"]) == room_id or str(gate["to"]) == room_id:
			linked.append(gate)
	return linked


static func other_room(gate: Dictionary, room_id: String) -> String:
	if str(gate["from"]) == room_id:
		return str(gate["to"])
	return str(gate["from"])
