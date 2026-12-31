class_name Dungeon3Logic
extends RefCounted
## Dungeon 3 randomizer logic as data: rooms, gates, checks, and item ids.
##
## Layout matches dungeon3_map_data.gd. Rules come from docs/DUNGEON_3.md.
## Every check, including the boss reward, is shuffleable. Reachability
## assumes worst-case small-key use. The Upper Vane Switch is not an item
## and never shuffles. Item ids are logic names, never ItemData.item_name.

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
const ITEM_UPPER_VANE := "upper_vane"

const LATER_ITEMS: PackedStringArray = [
	ITEM_EMBERSEED,
	ITEM_VINE_WHIP,
	ITEM_TIDE_PEARL,
]

const C2_CHECKS: PackedStringArray = [
	"d3_sw_c2_pearl",
	"d3_se_c2_ember",
	"d3_2f_terrace_c2_whip",
]

const SWORD_ONLY_CHECKS: PackedStringArray = [
	"d3_hub_chest",
	"d3_west_key_chest",
	"d3_sw_basin_chest",
	"d3_item_vault_chest",
]

const ROOMS: Array[Dictionary] = [
	{"id": "d3_entrance", "coord": Vector2i(1, 0), "name": "Entrance"},
	{"id": "d3_hub", "coord": Vector2i(1, 1), "name": "Central Vane Hub"},
	{"id": "d3_west_wind", "coord": Vector2i(0, 1), "name": "West Wind Corridor"},
	{"id": "d3_item_vault", "coord": Vector2i(0, 2), "name": "West Item Vault"},
	{"id": "d3_sw_basin", "coord": Vector2i(0, 0), "name": "Southwest Basin"},
	{"id": "d3_east_lock", "coord": Vector2i(2, 1), "name": "East Lock Hall"},
	{"id": "d3_miniboss", "coord": Vector2i(3, 1), "name": "Mini-boss Arena"},
	{"id": "d3_se_chamber", "coord": Vector2i(2, 0), "name": "Southeast Chamber"},
	{"id": "d3_ne_turbine", "coord": Vector2i(3, 2), "name": "Northeast Turbine"},
	{"id": "d3_ne_vault", "coord": Vector2i(2, 2), "name": "Northeast Key Vault"},
	{"id": "d3_north_fog", "coord": Vector2i(1, 2), "name": "North Fog Hall"},
	{"id": "d3_updraft", "coord": Vector2i(1, 3), "name": "North Updraft Lift"},
	{"id": "d3_nw_cache", "coord": Vector2i(0, 3), "name": "Northwest Cache"},
	{"id": "d3_2f_landing", "coord": Vector2i(1, 3), "name": "Updraft Landing", "upper": true},
	{"id": "d3_2f_vane", "coord": Vector2i(1, 2), "name": "Upper Vane Switch", "upper": true},
	{"id": "d3_sanctum", "coord": Vector2i(2, 2), "name": "Sanctum Gate Hall", "upper": true},
	{"id": "d3_boss_key", "coord": Vector2i(2, 3), "name": "Boss Key Terrace", "upper": true},
	{"id": "d3_boss_room", "coord": Vector2i(3, 2), "name": "Boss Room", "upper": true},
]

## kind: open, lock, fan, vane, boss, drop, lift.
## fan needs the Galeleaf Fan. vane needs the Upper Vane Switch.
## drop is one-way. lift is two-way. boss needs the Boss Key.
const GATES: Array[Dictionary] = [
	{"id": "d3_gate_entrance_hub", "from": "d3_entrance", "to": "d3_hub", "kind": "open"},
	{"id": "d3_gate_hub_west", "from": "d3_hub", "to": "d3_west_wind", "kind": "open"},
	{"id": "d3_gate_west_basin", "from": "d3_west_wind", "to": "d3_sw_basin", "kind": "open"},
	{"id": "d3_gate_west_item", "from": "d3_west_wind", "to": "d3_item_vault", "kind": "open"},
	{"id": "d3_lock_1", "from": "d3_hub", "to": "d3_east_lock", "kind": "lock"},
	{"id": "d3_lock_2", "from": "d3_hub", "to": "d3_north_fog", "kind": "lock"},
	{"id": "d3_gate_east_se", "from": "d3_east_lock", "to": "d3_se_chamber", "kind": "open"},
	{"id": "d3_gate_east_miniboss", "from": "d3_east_lock", "to": "d3_miniboss", "kind": "fan"},
	{"id": "d3_gate_miniboss_turbine", "from": "d3_miniboss", "to": "d3_ne_turbine", "kind": "open"},
	{"id": "d3_lock_3", "from": "d3_ne_turbine", "to": "d3_ne_vault", "kind": "lock"},
	{"id": "d3_shortcut_ne", "from": "d3_ne_vault", "to": "d3_east_lock", "kind": "drop"},
	{"id": "d3_shortcut_fog", "from": "d3_north_fog", "to": "d3_item_vault", "kind": "drop"},
	{"id": "d3_gate_fog_updraft", "from": "d3_north_fog", "to": "d3_updraft", "kind": "fan"},
	{"id": "d3_gate_updraft_cache", "from": "d3_updraft", "to": "d3_nw_cache", "kind": "fan"},
	{"id": "d3_lift_updraft", "from": "d3_updraft", "to": "d3_2f_landing", "kind": "lift"},
	{"id": "d3_warp_landing", "from": "d3_2f_landing", "to": "d3_hub", "kind": "drop"},
	{"id": "d3_gate_landing_vane", "from": "d3_2f_landing", "to": "d3_2f_vane", "kind": "open"},
	{"id": "d3_lock_4", "from": "d3_2f_landing", "to": "d3_boss_key", "kind": "lock"},
	{"id": "d3_drop_vane_fog", "from": "d3_2f_vane", "to": "d3_north_fog", "kind": "drop"},
	{"id": "d3_gate_vane_sanctum", "from": "d3_2f_vane", "to": "d3_sanctum", "kind": "vane"},
	{"id": "d3_shortcut_boss_key", "from": "d3_boss_key", "to": "d3_sanctum", "kind": "drop"},
	{"id": "d3_sanctum_gate", "from": "d3_sanctum", "to": "d3_boss_room", "kind": "boss"},
]

const CHECKS: Array[Dictionary] = [
	{"id": "d3_hub_chest", "room": "d3_hub", "vanilla": ITEM_DUNGEON_MAP, "requires_items": [], "placeable": true},
	{"id": "d3_west_key_chest", "room": "d3_west_wind", "vanilla": ITEM_SMALL_KEY, "requires_items": [], "placeable": true},
	{"id": "d3_sw_basin_chest", "room": "d3_sw_basin", "vanilla": ITEM_WAYFINDER, "requires_items": [], "placeable": true},
	{"id": "d3_sw_c2_pearl", "room": "d3_sw_basin", "vanilla": ITEM_FILLER, "requires_items": [ITEM_TIDE_PEARL], "placeable": true},
	{"id": "d3_item_vault_chest", "room": "d3_item_vault", "vanilla": ITEM_GALELEAF_FAN, "requires_items": [], "placeable": true},
	{"id": "d3_east_lock_chest", "room": "d3_east_lock", "vanilla": ITEM_SMALL_KEY, "requires_items": [], "placeable": true},
	{"id": "d3_se_c2_ember", "room": "d3_se_chamber", "vanilla": ITEM_FILLER, "requires_items": [ITEM_EMBERSEED], "placeable": true},
	{"id": "d3_miniboss_chest", "room": "d3_miniboss", "vanilla": ITEM_SMALL_KEY, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d3_ne_vault_chest", "room": "d3_ne_vault", "vanilla": ITEM_FILLER, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d3_north_fog_chest", "room": "d3_north_fog", "vanilla": ITEM_SMALL_KEY, "requires_items": [], "placeable": true},
	{"id": "d3_nw_cache_chest", "room": "d3_nw_cache", "vanilla": ITEM_FILLER, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d3_2f_vane_chest", "room": "d3_2f_vane", "vanilla": ITEM_FILLER, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": "d3_2f_terrace_c2_whip", "room": "d3_2f_landing", "vanilla": ITEM_FILLER, "requires_items": [ITEM_GALELEAF_FAN, ITEM_VINE_WHIP], "placeable": true},
	{"id": "d3_boss_key_chest", "room": "d3_boss_key", "vanilla": ITEM_BOSS_KEY, "requires_items": [ITEM_GALELEAF_FAN], "placeable": true},
	{"id": BOSS_REWARD_CHECK, "room": "d3_boss_room", "vanilla": ITEM_HEART_CONTAINER, "requires_items": [ITEM_GALELEAF_FAN, ITEM_UPPER_VANE], "placeable": true},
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
