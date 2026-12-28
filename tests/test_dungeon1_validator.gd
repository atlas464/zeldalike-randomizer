extends RefCounted
## Headless tests for the Dungeon 1 logic model and seed validator.
## Discovered by the headless runner as tests/test_*.gd. Each test_* method
## records checks on `failures` and `checks`, which the runner reads.

var tree: SceneTree
var suite_name: String = ""
var failures: PackedStringArray = PackedStringArray()
var checks: int = 0


func test_layout_matches_map_data() -> void:
	# Copied from dungeon_map_data.gd so this headless script does not load
	# gameplay autoloads. Keep these rows in sync with that file.
	var map_rooms: Array[Dictionary] = [
		{"id": "d1_entrance", "coord": Vector2i(1, 0), "chests": []},
		{"id": "d1_guard_room", "coord": Vector2i(0, 0), "chests": ["d1_guard_key1"]},
		{"id": "d1_map_alcove", "coord": Vector2i(-1, 0), "chests": ["d1_map_dungeon_map", "d1_c2_burrow"]},
		{"id": "d1_central_hub", "coord": Vector2i(1, 1), "chests": ["d1_hub_optional"]},
		{"id": "d1_west_hall", "coord": Vector2i(0, 1), "chests": ["d1_c2_galeleaf"]},
		{"id": "d1_miniboss", "coord": Vector2i(0, 2), "chests": ["d1_miniboss_emberseed"]},
		{"id": "d1_item_key_room", "coord": Vector2i(-1, 1), "chests": ["d1_itemkey_key2"]},
		{"id": "d1_vine_gate", "coord": Vector2i(2, 0), "chests": []},
		{"id": "d1_brazier_hall", "coord": Vector2i(2, 1), "chests": []},
		{"id": "d1_wayfinder_grove", "coord": Vector2i(3, 1), "chests": ["d1_wayfinder_wayfinder"]},
		{"id": "d1_boss_key_room", "coord": Vector2i(2, 2), "chests": ["d1_bosskey_boss_key"]},
		{"id": "d1_boss_antechamber", "coord": Vector2i(1, 2), "chests": ["d1_c2_vinewhip"]},
		{"id": "d1_boss_room", "coord": Vector2i(1, 3), "chests": []},
	]
	var map_links: Array[Dictionary] = [
		{"a": Vector2i(-1, 0), "b": Vector2i(0, 0), "kind": "open"},
		{"a": Vector2i(0, 0), "b": Vector2i(1, 0), "kind": "open"},
		{"a": Vector2i(1, 0), "b": Vector2i(2, 0), "kind": "open"},
		{"a": Vector2i(1, 0), "b": Vector2i(1, 1), "kind": "open"},
		{"a": Vector2i(-1, 1), "b": Vector2i(0, 1), "kind": "fire"},
		{"a": Vector2i(0, 1), "b": Vector2i(1, 1), "kind": "open"},
		{"a": Vector2i(0, 1), "b": Vector2i(0, 2), "kind": "lock"},
		{"a": Vector2i(1, 1), "b": Vector2i(1, 2), "kind": "open"},
		{"a": Vector2i(1, 2), "b": Vector2i(1, 3), "kind": "boss"},
		{"a": Vector2i(2, 0), "b": Vector2i(2, 1), "kind": "fire"},
		{"a": Vector2i(2, 1), "b": Vector2i(3, 1), "kind": "open"},
		{"a": Vector2i(2, 1), "b": Vector2i(2, 2), "kind": "lock"},
		{"a": Vector2i(2, 2), "b": Vector2i(1, 2), "kind": "drop"},
	]
	_assert_eq(Dungeon1Logic.ROOMS.size(), map_rooms.size(), "room count matches map data")
	for map_room in map_rooms:
		var logic_room := Dungeon1Logic.room_by_coord(map_room["coord"])
		_assert_true(not logic_room.is_empty(), "logic has room at %s" % map_room["coord"])
		_assert_eq(logic_room.get("id", ""), map_room["id"], "room id at %s" % map_room["coord"])
		for chest_id in map_room["chests"]:
			var check := Dungeon1Logic.check_by_id(str(chest_id))
			_assert_true(not check.is_empty(), "logic has check %s" % chest_id)
			_assert_eq(check.get("room", ""), map_room["id"], "check %s sits in %s" % [chest_id, map_room["id"]])
	_assert_eq(Dungeon1Logic.GATES.size(), map_links.size(), "gate count matches map links")
	for link in map_links:
		_assert_true(_has_matching_gate(link), "logic has %s link %s-%s" % [link["kind"], link["a"], link["b"]])
	_assert_eq(Dungeon1Logic.placeable_check_ids().size(), 10, "10 placeable checks")
	_assert_true(Dungeon1Logic.check_by_id(Dungeon1Logic.BOSS_REWARD_CHECK).get("placeable", true) == false, "boss reward is not a shuffle slot")


func test_vanilla_placement_is_beatable() -> void:
	var result := Dungeon1Validator.validate(Dungeon1Logic.vanilla_placement())
	_assert_true(result["beatable"], "vanilla placement is beatable")
	_assert_true(result["boss_reward_reachable"], "vanilla boss reward is reachable")
	_assert_true(result["errors"].is_empty(), "vanilla placement has no adapter errors")
	_assert_true(result["reachable_rooms"].has("d1_boss_room"), "vanilla search enters the boss room")
	_assert_true(result["reachable_checks"].has("d1_guard_key1"), "vanilla guard key is reachable")
	_assert_true(result["reachable_checks"].has("d1_miniboss_emberseed"), "vanilla Emberseed is reachable")
	_assert_true(result["reachable_checks"].has("d1_itemkey_key2"), "vanilla Key 2 is reachable")
	_assert_true(result["reachable_checks"].has("d1_bosskey_boss_key"), "vanilla Boss Key is reachable")


func test_vanilla_c2_checks_stay_unreachable_without_later_items() -> void:
	var result := Dungeon1Validator.validate(Dungeon1Logic.vanilla_placement())
	for check_id in Dungeon1Logic.C2_CHECKS:
		_assert_true(result["unreachable_checks"].has(check_id), "vanilla %s needs a later item" % check_id)
	_assert_eq(result["unreachable_checks"].size(), 3, "vanilla leaves only the three C2 checks unreachable")
	_assert_true(result["reachable_rooms"].has("d1_map_alcove"), "C2 burrow room is reachable with the sword")
	_assert_true(result["reachable_rooms"].has("d1_west_hall"), "C2 galeleaf room is reachable with the sword")
	_assert_true(result["reachable_rooms"].has("d1_boss_antechamber"), "C2 vine whip room is reachable with the sword")


func test_later_items_open_c2_checks() -> void:
	var result := Dungeon1Validator.validate(
		Dungeon1Logic.vanilla_placement(),
		{"starting_items": [Dungeon1Logic.ITEM_BURROW_FORM, Dungeon1Logic.ITEM_GALELEAF_FAN, Dungeon1Logic.ITEM_VINE_WHIP]}
	)
	_assert_true(result["beatable"], "vanilla stays beatable when later items are owned")
	_assert_true(result["unreachable_checks"].is_empty(), "later items make every check reachable on vanilla")
	var placed := Dungeon1Logic.vanilla_placement()
	placed["d1_guard_key1"] = Dungeon1Logic.ITEM_BURROW_FORM
	placed["d1_hub_optional"] = Dungeon1Logic.ITEM_SMALL_KEY
	var from_check := Dungeon1Validator.validate(placed)
	_assert_true(from_check["reachable_checks"].has("d1_c2_burrow"), "Burrow Form found in a check opens d1_c2_burrow")


func test_one_way_drop_cannot_be_climbed() -> void:
	var result := Dungeon1Validator.validate(Dungeon1Logic.vanilla_placement())
	# Sword-only rooms include the antechamber through the hub. The Boss Key
	# Room sits behind Lock 2, and the drop does not climb back up.
	var start_search := Dungeon1Validator.search_reachability({}, [])
	_assert_true(start_search["reachable_rooms"].has("d1_boss_antechamber"), "antechamber is reachable with the sword")
	_assert_true(not start_search["reachable_rooms"].has("d1_boss_key_room"), "drop does not climb from antechamber to Boss Key Room")
	_assert_true(result["reachable_rooms"].has("d1_boss_key_room"), "vanilla still reaches Boss Key Room through Lock 2")
	var drop := Dungeon1Logic.gate_by_id("d1_ledge_drop")
	_assert_eq(drop.get("kind", ""), "drop", "ledge gate is a drop")
	_assert_eq(drop.get("from", ""), "d1_boss_key_room", "drop starts in the Boss Key Room")
	_assert_eq(drop.get("to", ""), "d1_boss_antechamber", "drop lands in the antechamber")
	_assert_true(Dungeon1Logic.gate_is_one_way(drop), "drop is one-way")


func test_local_key_shuffle_rules_hold() -> void:
	# Local key shuffle moves keys among Dungeon 1 checks. These cases keep
	# the Emberseed in its vanilla check, so a key in the mini-boss chest is
	# covered separately: that slot's vanilla item is the Emberseed, and the
	# spec does not say where a displaced dungeon item goes.
	var legal := 0
	var sword := Dungeon1Logic.SWORD_ONLY_CHECKS
	var key2_slots := _pre_lock_2_slots_keeping_emberseed()
	var boss_slots := _boss_key_slots_keeping_emberseed()
	for key1 in sword:
		for key2 in key2_slots:
			if key2 == key1:
				continue
			for boss in boss_slots:
				if boss == key1 or boss == key2:
					continue
				var placement := _swap_keys_from_vanilla(key1, key2, boss)
				var violations := Dungeon1Validator.local_key_shuffle_violations(placement)
				_assert_true(violations.is_empty(), "legal local shuffle %s/%s/%s has no rule violations" % [key1, key2, boss])
				_assert_eq(placement["d1_miniboss_emberseed"], Dungeon1Logic.ITEM_EMBERSEED, "Emberseed stays in the mini-boss check")
				var result := Dungeon1Validator.validate(placement)
				_assert_true(result["beatable"], "legal local shuffle %s/%s/%s is beatable" % [key1, key2, boss])
				legal += 1
	_assert_true(legal > 0, "enumerated at least one legal local key shuffle")
	print("  legal local key shuffles checked: %d" % legal)

	# Key 2 may sit in the mini-boss check. With the Emberseed moved to a
	# sword-only check, that placement is beatable. The spec allows the slot
	# and does not name the Emberseed destination.
	var key2_in_miniboss := Dungeon1Logic.vanilla_placement()
	key2_in_miniboss["d1_itemkey_key2"] = Dungeon1Logic.ITEM_FILLER
	key2_in_miniboss["d1_hub_optional"] = Dungeon1Logic.ITEM_EMBERSEED
	key2_in_miniboss["d1_miniboss_emberseed"] = Dungeon1Logic.ITEM_SMALL_KEY
	_assert_true(Dungeon1Validator.local_key_shuffle_violations(key2_in_miniboss).is_empty(), "Key 2 in the mini-boss check matches local shuffle slot rules")
	_assert_true(Dungeon1Validator.validate(key2_in_miniboss)["beatable"], "Key 2 in the mini-boss check is beatable when the Emberseed is sword-reachable")

	var key1_behind := Dungeon1Logic.vanilla_placement()
	key1_behind["d1_guard_key1"] = Dungeon1Logic.ITEM_FILLER
	key1_behind["d1_miniboss_emberseed"] = Dungeon1Logic.ITEM_SMALL_KEY
	key1_behind["d1_itemkey_key2"] = Dungeon1Logic.ITEM_EMBERSEED
	_assert_true(not Dungeon1Validator.local_key_shuffle_violations(key1_behind).is_empty(), "both small keys behind Lock 1 break local shuffle rules")
	_assert_true(not Dungeon1Validator.validate(key1_behind)["beatable"], "both small keys behind Lock 1 are reported unbeatable")

	var key_in_c2 := Dungeon1Logic.vanilla_placement()
	key_in_c2["d1_guard_key1"] = Dungeon1Logic.ITEM_FILLER
	key_in_c2["d1_c2_burrow"] = Dungeon1Logic.ITEM_SMALL_KEY
	_assert_true(not Dungeon1Validator.local_key_shuffle_violations(key_in_c2).is_empty(), "small key in a C2 check breaks local shuffle rules")
	_assert_true(not Dungeon1Validator.validate(key_in_c2)["beatable"], "small key in a C2 check is reported unbeatable without Burrow Form")

	var key_behind_lock_2 := Dungeon1Logic.vanilla_placement()
	key_behind_lock_2["d1_itemkey_key2"] = Dungeon1Logic.ITEM_FILLER
	key_behind_lock_2["d1_bosskey_boss_key"] = Dungeon1Logic.ITEM_SMALL_KEY
	key_behind_lock_2["d1_hub_optional"] = Dungeon1Logic.ITEM_BOSS_KEY
	# Boss Key moved out, but the second small key is still behind Lock 2 and
	# the Boss Key is reachable, so this particular table can be beatable.
	# The spec still forbids the small-key slot. A needed key behind Lock 2
	# is covered in the stranded-key test.
	_assert_true(not Dungeon1Validator.local_key_shuffle_violations(key_behind_lock_2).is_empty(), "small key behind Lock 2 breaks local shuffle rules")

	var boss_in_c2 := Dungeon1Logic.vanilla_placement()
	boss_in_c2["d1_c2_vinewhip"] = Dungeon1Logic.ITEM_BOSS_KEY
	boss_in_c2["d1_bosskey_boss_key"] = Dungeon1Logic.ITEM_FILLER
	_assert_true(not Dungeon1Validator.local_key_shuffle_violations(boss_in_c2).is_empty(), "Boss Key in a C2 check breaks local shuffle rules")
	_assert_true(not Dungeon1Validator.validate(boss_in_c2)["beatable"], "Boss Key in a C2 check is reported unbeatable without Vine Whip")


func test_key_stranded_behind_its_own_lock_is_reported_unbeatable() -> void:
	# Emberseed stays behind Lock 1. Both small keys also sit behind Lock 1,
	# so Lock 1 never opens.
	var stranded := Dungeon1Logic.vanilla_placement()
	stranded["d1_guard_key1"] = Dungeon1Logic.ITEM_FILLER
	stranded["d1_hub_optional"] = Dungeon1Logic.ITEM_FILLER
	stranded["d1_map_dungeon_map"] = Dungeon1Logic.ITEM_FILLER
	stranded["d1_miniboss_emberseed"] = Dungeon1Logic.ITEM_SMALL_KEY
	stranded["d1_itemkey_key2"] = Dungeon1Logic.ITEM_SMALL_KEY
	stranded["d1_wayfinder_wayfinder"] = Dungeon1Logic.ITEM_EMBERSEED
	var result := Dungeon1Validator.validate(stranded)
	_assert_true(not result["beatable"], "placement stranding both keys behind Lock 1 is reported unbeatable")
	_assert_true(not result["boss_reward_reachable"], "stranded-key placement cannot reach the boss reward")
	_assert_true(result["unreachable_checks"].has("d1_miniboss_emberseed"), "key behind Lock 1 is listed unreachable")
	_assert_true(result["unreachable_checks"].has(Dungeon1Logic.BOSS_REWARD_CHECK), "boss reward is listed unreachable when a key is stranded")

	# The only small key sits in the mini-boss chest, which Lock 1 guards.
	var one_key := Dungeon1Logic.vanilla_placement()
	one_key["d1_guard_key1"] = Dungeon1Logic.ITEM_FILLER
	one_key["d1_miniboss_emberseed"] = Dungeon1Logic.ITEM_SMALL_KEY
	one_key["d1_itemkey_key2"] = Dungeon1Logic.ITEM_EMBERSEED
	var one_result := Dungeon1Validator.validate(one_key)
	_assert_true(not one_result["beatable"], "the only key stranded behind Lock 1 is reported unbeatable")
	_assert_true(one_result["unreachable_checks"].has("d1_miniboss_emberseed"), "stranded mini-boss key is listed unreachable")

	# Boss Key stays behind Lock 2. The second small key sits in a C2 check,
	# so Lock 2 never opens without the Galeleaf Fan.
	var lock_2 := Dungeon1Logic.vanilla_placement()
	lock_2["d1_itemkey_key2"] = Dungeon1Logic.ITEM_FILLER
	lock_2["d1_c2_galeleaf"] = Dungeon1Logic.ITEM_SMALL_KEY
	var lock_2_result := Dungeon1Validator.validate(lock_2)
	_assert_true(not lock_2_result["beatable"], "second key stranded in a C2 check is reported unbeatable")
	_assert_true(lock_2_result["unreachable_checks"].has("d1_bosskey_boss_key"), "Boss Key behind Lock 2 is listed unreachable")
	_assert_true(lock_2_result["unreachable_checks"].has(Dungeon1Logic.BOSS_REWARD_CHECK), "boss reward is unreachable when Lock 2 cannot open")


func test_placement_adapter_accepts_item_data_and_aliases() -> void:
	var small_key := load("res://items/small_key.tres") as ItemData
	var boss_key := load("res://items/boss_key.tres") as ItemData
	var emberseed := load("res://items/emberseed.tres") as ItemData
	var dungeon_map := load("res://items/dungeon_map.tres") as ItemData
	var wayfinder := load("res://items/wayfinder.tres") as ItemData
	var placement := {
		"d1_guard_key1": small_key,
		"d1_map_dungeon_map": dungeon_map,
		"d1_hub_optional": {"item_id": "filler"},
		"d1_miniboss_emberseed": emberseed,
		"d1_itemkey_key2": "res://items/small_key.tres",
		"d1_wayfinder_wayfinder": wayfinder,
		"d1_bosskey_boss_key": boss_key,
		"d1_c2_burrow": "optional bonus",
		"d1_c2_galeleaf": "Currency Shard",
		"d1_c2_vinewhip": "",
	}
	var result := Dungeon1Validator.validate(placement)
	_assert_true(result["beatable"], "adapter placement using ItemData and paths is beatable")
	_assert_eq(Dungeon1Validator.normalize_item("Key 1"), Dungeon1Logic.ITEM_SMALL_KEY, "Key 1 alias maps to small_key")
	_assert_eq(Dungeon1Validator.normalize_item("Key 2"), Dungeon1Logic.ITEM_SMALL_KEY, "Key 2 alias maps to small_key")
	_assert_eq(Dungeon1Validator.normalize_item(small_key), Dungeon1Logic.ITEM_SMALL_KEY, "small key ItemData maps by flag")
	_assert_eq(Dungeon1Validator.normalize_item(emberseed), Dungeon1Logic.ITEM_EMBERSEED, "Emberseed ItemData maps by fire flags")
	var unknown := Dungeon1Validator.validate({"not_a_check": "small_key"})
	_assert_true(not unknown["errors"].is_empty(), "unknown check ids are reported")


## Move the three key items onto the chosen checks, starting from vanilla.
## Non-key items that leave a destination check fill the vacated key slots.
func _swap_keys_from_vanilla(key1: String, key2: String, boss: String) -> Dictionary:
	var placement := Dungeon1Logic.vanilla_placement()
	var targets: Array[String] = [key1, key2, boss]
	var saved: Dictionary = {}
	for check_id in targets:
		saved[check_id] = str(placement[check_id])
	for check_id in Dungeon1Logic.placeable_check_ids():
		var held := str(placement[check_id])
		if held == Dungeon1Logic.ITEM_SMALL_KEY or held == Dungeon1Logic.ITEM_BOSS_KEY:
			placement[check_id] = Dungeon1Logic.ITEM_FILLER
	placement[key1] = Dungeon1Logic.ITEM_SMALL_KEY
	placement[key2] = Dungeon1Logic.ITEM_SMALL_KEY
	placement[boss] = Dungeon1Logic.ITEM_BOSS_KEY
	var holes: Array[String] = []
	for check_id in ["d1_guard_key1", "d1_itemkey_key2", "d1_bosskey_boss_key"]:
		if str(placement[check_id]) == Dungeon1Logic.ITEM_FILLER:
			holes.append(check_id)
	for check_id in targets:
		var item_id := str(saved[check_id])
		if item_id == Dungeon1Logic.ITEM_SMALL_KEY or item_id == Dungeon1Logic.ITEM_BOSS_KEY:
			continue
		if holes.is_empty():
			break
		placement[holes.pop_front()] = item_id
	return placement


func _pre_lock_2_slots_keeping_emberseed() -> PackedStringArray:
	var slots := PackedStringArray()
	for check_id in Dungeon1Logic.PRE_LOCK_2_CHECKS:
		if check_id != "d1_miniboss_emberseed":
			slots.append(check_id)
	return slots


func _boss_key_slots_keeping_emberseed() -> PackedStringArray:
	var slots := PackedStringArray()
	for check_id in Dungeon1Logic.placeable_check_ids():
		if Dungeon1Logic.C2_CHECKS.has(check_id):
			continue
		if check_id == "d1_miniboss_emberseed":
			continue
		slots.append(check_id)
	return slots


func _has_matching_gate(link: Dictionary) -> bool:
	var room_a := Dungeon1Logic.room_by_coord(link["a"])
	var room_b := Dungeon1Logic.room_by_coord(link["b"])
	if room_a.is_empty() or room_b.is_empty():
		return false
	var id_a := str(room_a["id"])
	var id_b := str(room_b["id"])
	var kind := str(link["kind"])
	for gate in Dungeon1Logic.GATES:
		if str(gate["kind"]) != kind:
			continue
		var from_id := str(gate["from"])
		var to_id := str(gate["to"])
		if kind == "drop":
			if from_id == id_a and to_id == id_b:
				return true
		elif (from_id == id_a and to_id == id_b) or (from_id == id_b and to_id == id_a):
			return true
	return false


func _assert_true(cond: bool, message: String) -> void:
	checks += 1
	if cond:
		return
	failures.append(message)
	printerr("    FAIL  %s" % message)


func _assert_eq(actual: Variant, expected: Variant, message: String) -> void:
	checks += 1
	if actual == expected:
		return
	var text := "%s (got %s, expected %s)" % [message, actual, expected]
	failures.append(text)
	printerr("    FAIL  %s" % text)
