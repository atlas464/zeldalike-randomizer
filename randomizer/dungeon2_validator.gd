class_name Dungeon2Validator
extends RefCounted
## Reachability search and seed validator for Dungeon 2.
##
## Every check is a shuffle slot, including the Vine Whip chest and the boss
## reward. Small-key locks branch under worst-case key use. The Counterweight
## Switch is pulled once the Counterweight Room is reached with the Vine Whip.


static func validate(placement: Dictionary, options: Dictionary = {}) -> Dictionary:
	var parsed := normalize_placement(placement)
	var start_items := _normalize_item_list(options.get("starting_items", []))
	var search := search_reachability(parsed["placement"], start_items)
	var unreachable := PackedStringArray()
	for check_id in Dungeon2Logic.all_check_ids():
		if not search["reachable_checks"].has(check_id):
			unreachable.append(check_id)
	var boss_ok: bool = bool(search.get("worst_case_boss", false))
	return {
		"beatable": boss_ok,
		"boss_reward_reachable": boss_ok,
		"unreachable_checks": unreachable,
		"reachable_checks": _keys_as_strings(search["reachable_checks"]),
		"reachable_rooms": _keys_as_strings(search["reachable_rooms"]),
		"collected_items": search["collected_items"],
		"errors": parsed["errors"],
	}


static func search_reachability(placement: Dictionary, starting_items: Array = []) -> Dictionary:
	var start := _initial_state(starting_items)
	var stack: Array[Dictionary] = [start]
	var seen: Dictionary = {}
	var reachable_checks: Dictionary = {}
	var reachable_rooms: Dictionary = {}
	var collected_items: Dictionary = {}
	var worst_case_boss := true
	var saw_terminal := false
	while not stack.is_empty():
		var state: Dictionary = stack.pop_back()
		state = _expand_and_collect(state, placement)
		var key := _state_key(state)
		if seen.has(key):
			continue
		seen[key] = true
		_union_into(reachable_rooms, state["rooms"])
		_union_into(reachable_checks, state["collected"])
		_union_into(collected_items, state["items"])
		var remaining := _remaining_keys(state)
		var branched := false
		if remaining > 0:
			for gate in Dungeon2Logic.GATES:
				if str(gate["kind"]) != "lock":
					continue
				var lock_id := str(gate["id"])
				if state["opened_locks"].has(lock_id):
					continue
				if not _lock_is_reachable(state, gate):
					continue
				stack.append(_open_lock(state, lock_id))
				branched = true
		if not branched:
			saw_terminal = true
			if not state["collected"].has(Dungeon2Logic.BOSS_REWARD_CHECK):
				worst_case_boss = false
	if not saw_terminal:
		worst_case_boss = false
	return {
		"reachable_checks": reachable_checks,
		"reachable_rooms": reachable_rooms,
		"collected_items": collected_items,
		"worst_case_boss": worst_case_boss,
	}


static func normalize_placement(placement: Dictionary) -> Dictionary:
	var normalized := {}
	var errors := PackedStringArray()
	for check_id in Dungeon2Logic.placeable_check_ids():
		normalized[check_id] = Dungeon2Logic.ITEM_FILLER
	for raw_id in placement.keys():
		var check_id := str(raw_id)
		if Dungeon2Logic.check_by_id(check_id).is_empty():
			errors.append("unknown check: %s" % check_id)
			continue
		var item_id := normalize_item(placement[raw_id])
		if item_id == "":
			errors.append("unreadable item at %s" % check_id)
			normalized[check_id] = Dungeon2Logic.ITEM_FILLER
		else:
			normalized[check_id] = item_id
	return {"placement": normalized, "errors": errors}


static func normalize_item(value: Variant) -> String:
	if value == null:
		return Dungeon2Logic.ITEM_FILLER
	if value is ItemData:
		return _item_from_data(value as ItemData)
	if value is Dictionary:
		var row: Dictionary = value
		if row.has("item"):
			return normalize_item(row["item"])
		if row.has("item_id"):
			return normalize_item(row["item_id"])
		if row.has("id"):
			return normalize_item(row["id"])
		if row.has("path"):
			return normalize_item(row["path"])
		return ""
	var text := str(value).strip_edges()
	if text == "":
		return Dungeon2Logic.ITEM_FILLER
	if text.begins_with("res://") and ResourceLoader.exists(text):
		var loaded := load(text)
		if loaded is ItemData:
			return _item_from_data(loaded as ItemData)
	return _alias_item_id(text)


static func local_key_shuffle_violations(placement: Dictionary) -> PackedStringArray:
	var parsed := normalize_placement(placement)
	var table: Dictionary = parsed["placement"]
	var violations := PackedStringArray()
	var small_key_checks := PackedStringArray()
	var boss_key_checks := PackedStringArray()
	for check_id in Dungeon2Logic.placeable_check_ids():
		var item_id := str(table.get(check_id, Dungeon2Logic.ITEM_FILLER))
		if item_id == Dungeon2Logic.ITEM_SMALL_KEY:
			small_key_checks.append(check_id)
		elif item_id == Dungeon2Logic.ITEM_BOSS_KEY:
			boss_key_checks.append(check_id)
	if small_key_checks.size() != 3:
		violations.append("local key shuffle needs exactly 3 small keys in Dungeon 2 checks")
	if boss_key_checks.size() != 1:
		violations.append("local key shuffle needs exactly 1 Boss Key in a Dungeon 2 check")
	return violations


static func is_local_key_shuffle(placement: Dictionary) -> bool:
	return local_key_shuffle_violations(placement).is_empty()


static func _initial_state(starting_items: Array) -> Dictionary:
	var items := {}
	var small_keys := 0
	for raw in starting_items:
		var item_id := normalize_item(raw)
		if item_id == "" or item_id == Dungeon2Logic.ITEM_FILLER:
			continue
		if item_id == Dungeon2Logic.ITEM_SMALL_KEY:
			small_keys += 1
		else:
			items[item_id] = true
	return {
		"rooms": {},
		"collected": {},
		"opened_locks": {},
		"items": items,
		"small_keys_found": small_keys,
	}


static func _expand_and_collect(state: Dictionary, placement: Dictionary) -> Dictionary:
	var next := _clone_state(state)
	var progressed := true
	while progressed:
		progressed = false
		next["rooms"] = _flood_rooms(next)
		if next["rooms"].has("d2_counterweight") and next["items"].has(Dungeon2Logic.ITEM_VINE_WHIP):
			if not next["items"].has(Dungeon2Logic.ITEM_CANOPY_SWITCH):
				next["items"][Dungeon2Logic.ITEM_CANOPY_SWITCH] = true
				progressed = true
		for check in Dungeon2Logic.CHECKS:
			var check_id := str(check["id"])
			if next["collected"].has(check_id):
				continue
			if not next["rooms"].has(str(check["room"])):
				continue
			if not _has_required_items(next, check.get("requires_items", [])):
				continue
			next["collected"][check_id] = true
			progressed = true
			_grant_item(next, str(placement.get(check_id, Dungeon2Logic.ITEM_FILLER)))
	return next


static func _flood_rooms(state: Dictionary) -> Dictionary:
	var rooms := {Dungeon2Logic.START_ROOM: true}
	var queue: Array[String] = [Dungeon2Logic.START_ROOM]
	while not queue.is_empty():
		var room_id: String = queue.pop_back()
		for gate in Dungeon2Logic.linked_gates(room_id):
			if not _can_traverse(state, gate, room_id):
				continue
			var dest := Dungeon2Logic.other_room(gate, room_id)
			if rooms.has(dest):
				continue
			rooms[dest] = true
			queue.append(dest)
	return rooms


static func _can_traverse(state: Dictionary, gate: Dictionary, from_room: String) -> bool:
	var kind := str(gate["kind"])
	if kind == "drop" and str(gate["from"]) != from_room:
		return false
	match kind:
		"open", "drop":
			return true
		"whip", "ladder":
			return state["items"].has(Dungeon2Logic.ITEM_VINE_WHIP)
		"switch_whip":
			return (
				state["items"].has(Dungeon2Logic.ITEM_VINE_WHIP)
				and state["items"].has(Dungeon2Logic.ITEM_CANOPY_SWITCH)
			)
		"boss":
			return state["items"].has(Dungeon2Logic.ITEM_BOSS_KEY)
		"lock":
			return state["opened_locks"].has(str(gate["id"]))
		_:
			return false


static func _has_required_items(state: Dictionary, required: Variant) -> bool:
	for item_id in required:
		if not state["items"].has(str(item_id)):
			return false
	return true


static func _grant_item(state: Dictionary, item_id: String) -> void:
	if item_id == "" or item_id == Dungeon2Logic.ITEM_FILLER or item_id == Dungeon2Logic.ITEM_CANOPY_SWITCH:
		return
	if item_id == Dungeon2Logic.ITEM_SMALL_KEY:
		state["small_keys_found"] = int(state["small_keys_found"]) + 1
		return
	state["items"][item_id] = true


static func _remaining_keys(state: Dictionary) -> int:
	return int(state["small_keys_found"]) - state["opened_locks"].size()


static func _lock_is_reachable(state: Dictionary, gate: Dictionary) -> bool:
	return state["rooms"].has(str(gate["from"])) or state["rooms"].has(str(gate["to"]))


static func _open_lock(state: Dictionary, lock_id: String) -> Dictionary:
	var next := _clone_state(state)
	next["opened_locks"][lock_id] = true
	return next


static func _clone_state(state: Dictionary) -> Dictionary:
	return {
		"rooms": state["rooms"].duplicate(),
		"collected": state["collected"].duplicate(),
		"opened_locks": state["opened_locks"].duplicate(),
		"items": state["items"].duplicate(),
		"small_keys_found": int(state["small_keys_found"]),
	}


static func _state_key(state: Dictionary) -> String:
	var collected := _keys_as_strings(state["collected"])
	collected.sort()
	var locks := _keys_as_strings(state["opened_locks"])
	locks.sort()
	var switched := "1" if state["items"].has(Dungeon2Logic.ITEM_CANOPY_SWITCH) else "0"
	return "%s|%s|%s" % [",".join(collected), ",".join(locks), switched]


static func _union_into(target: Dictionary, source: Dictionary) -> void:
	for key in source.keys():
		target[key] = true


static func _keys_as_strings(table: Dictionary) -> PackedStringArray:
	var keys := PackedStringArray()
	for key in table.keys():
		keys.append(str(key))
	return keys


static func _normalize_item_list(values: Variant) -> Array:
	var items: Array = []
	if values is Array or values is PackedStringArray:
		for value in values:
			items.append(value)
	return items


static func _item_from_data(item: ItemData) -> String:
	if item.is_small_key:
		return Dungeon2Logic.ITEM_SMALL_KEY
	if item.is_boss_key:
		return Dungeon2Logic.ITEM_BOSS_KEY
	if item.is_dungeon_map:
		return Dungeon2Logic.ITEM_DUNGEON_MAP
	if item.is_wayfinder:
		return Dungeon2Logic.ITEM_WAYFINDER
	if item.vine_whip:
		return Dungeon2Logic.ITEM_VINE_WHIP
	if item.fire_projectile or item.ignites_fire:
		return Dungeon2Logic.ITEM_EMBERSEED
	if item.grants_max_health > 0:
		return Dungeon2Logic.ITEM_HEART_CONTAINER
	var from_path := _alias_item_id(item.resource_path)
	if from_path != "":
		return from_path
	return Dungeon2Logic.ITEM_FILLER


static func _alias_item_id(raw: String) -> String:
	var text := raw.strip_edges().to_lower()
	if text.begins_with("res://"):
		text = text.get_file().get_basename()
	text = text.replace("-", "_").replace(" ", "_")
	match text:
		"small_key", "d2_small_key", "key", "key_1", "key_2", "key_3":
			return Dungeon2Logic.ITEM_SMALL_KEY
		"boss_key", "d2_boss_key":
			return Dungeon2Logic.ITEM_BOSS_KEY
		"vine_whip", "d2_vine_whip":
			return Dungeon2Logic.ITEM_VINE_WHIP
		"dungeon_map", "d2_dungeon_map", "map":
			return Dungeon2Logic.ITEM_DUNGEON_MAP
		"wayfinder", "d2_wayfinder":
			return Dungeon2Logic.ITEM_WAYFINDER
		"emberseed":
			return Dungeon2Logic.ITEM_EMBERSEED
		"galeleaf_fan", "galeleaf":
			return Dungeon2Logic.ITEM_GALELEAF_FAN
		"tide_pearl", "tidepearl":
			return Dungeon2Logic.ITEM_TIDE_PEARL
		"thornbloom_bow", "thornbloom":
			return Dungeon2Logic.ITEM_THORNBLOOM_BOW
		"heart_container", "boss_reward":
			return Dungeon2Logic.ITEM_HEART_CONTAINER
		"filler", "optional", "currency", "currency_shard":
			return Dungeon2Logic.ITEM_FILLER
		_:
			if text.is_valid_identifier() or text.contains("_"):
				return text
			return ""
