class_name Dungeon3Validator
extends RefCounted
## Reachability search for the Dungeon 3 vanilla layout.
## Shuffle seed-checking rules are on hold; this only asks whether a placement
## can reach the boss under worst-case small-key use.


static func validate(placement: Dictionary, options: Dictionary = {}) -> Dictionary:
	var parsed := normalize_placement(placement)
	var start_items := _normalize_item_list(options.get("starting_items", []))
	var search := search_reachability(parsed["placement"], start_items)
	var unreachable := PackedStringArray()
	for check_id in Dungeon3Logic.all_check_ids():
		if not search["reachable_checks"].has(check_id):
			unreachable.append(check_id)
	var boss_ok: bool = search["reachable_checks"].has(Dungeon3Logic.BOSS_REWARD_CHECK)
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
		if remaining <= 0:
			continue
		for gate in Dungeon3Logic.GATES:
			if str(gate["kind"]) != "lock":
				continue
			var lock_id := str(gate["id"])
			if state["opened_locks"].has(lock_id):
				continue
			if not _lock_is_reachable(state, gate):
				continue
			stack.append(_open_lock(state, lock_id))
	return {
		"reachable_checks": reachable_checks,
		"reachable_rooms": reachable_rooms,
		"collected_items": collected_items,
	}


static func normalize_placement(placement: Dictionary) -> Dictionary:
	var normalized := {}
	var errors := PackedStringArray()
	for check_id in Dungeon3Logic.placeable_check_ids():
		normalized[check_id] = Dungeon3Logic.ITEM_FILLER
	for raw_id in placement.keys():
		var check_id := str(raw_id)
		if Dungeon3Logic.check_by_id(check_id).is_empty():
			errors.append("unknown check: %s" % check_id)
			continue
		var item_id := normalize_item(placement[raw_id])
		if item_id == "":
			errors.append("unreadable item at %s" % check_id)
			normalized[check_id] = Dungeon3Logic.ITEM_FILLER
		else:
			normalized[check_id] = item_id
	return {"placement": normalized, "errors": errors}


static func normalize_item(value: Variant) -> String:
	if value == null:
		return Dungeon3Logic.ITEM_FILLER
	if value is ItemData:
		return _item_from_data(value as ItemData)
	var text := str(value).strip_edges()
	if text == "":
		return Dungeon3Logic.ITEM_FILLER
	if text.begins_with("res://") and ResourceLoader.exists(text):
		var loaded := load(text)
		if loaded is ItemData:
			return _item_from_data(loaded as ItemData)
	return _alias_item_id(text)


static func _initial_state(starting_items: Array) -> Dictionary:
	var items := {}
	var small_keys := 0
	for raw in starting_items:
		var item_id := normalize_item(raw)
		if item_id == "" or item_id == Dungeon3Logic.ITEM_FILLER:
			continue
		if item_id == Dungeon3Logic.ITEM_SMALL_KEY:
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
		if next["rooms"].has("d3_switch_terrace") and next["items"].has(Dungeon3Logic.ITEM_GALELEAF_FAN):
			if not next["items"].has(Dungeon3Logic.ITEM_GALE_SWITCH):
				next["items"][Dungeon3Logic.ITEM_GALE_SWITCH] = true
				progressed = true
		if next["rooms"].has("d3_vane_chamber") and next["items"].has(Dungeon3Logic.ITEM_GALELEAF_FAN):
			if not next["items"].has(Dungeon3Logic.ITEM_VANE_WHEEL):
				next["items"][Dungeon3Logic.ITEM_VANE_WHEEL] = true
				progressed = true
		for check in Dungeon3Logic.CHECKS:
			var check_id := str(check["id"])
			if next["collected"].has(check_id):
				continue
			if not next["rooms"].has(str(check["room"])):
				continue
			if not _has_required_items(next, check.get("requires_items", [])):
				continue
			next["collected"][check_id] = true
			progressed = true
			_grant_item(next, str(placement.get(check_id, Dungeon3Logic.ITEM_FILLER)))
	return next


static func _flood_rooms(state: Dictionary) -> Dictionary:
	var rooms := {Dungeon3Logic.START_ROOM: true}
	var queue: Array[String] = [Dungeon3Logic.START_ROOM]
	while not queue.is_empty():
		var room_id: String = queue.pop_back()
		for gate in Dungeon3Logic.linked_gates(room_id):
			if not _can_traverse(state, gate):
				continue
			var dest := Dungeon3Logic.other_room(gate, room_id)
			if rooms.has(dest):
				continue
			rooms[dest] = true
			queue.append(dest)
	return rooms


static func _can_traverse(state: Dictionary, gate: Dictionary) -> bool:
	var kind := str(gate["kind"])
	match kind:
		"open":
			return true
		"fan", "lift":
			return state["items"].has(Dungeon3Logic.ITEM_GALELEAF_FAN)
		"boss":
			return (
				state["items"].has(Dungeon3Logic.ITEM_BOSS_KEY)
				and state["items"].has(Dungeon3Logic.ITEM_GALE_SWITCH)
				and state["items"].has(Dungeon3Logic.ITEM_VANE_WHEEL)
			)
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
	if item_id == "" or item_id == Dungeon3Logic.ITEM_FILLER:
		return
	if item_id == Dungeon3Logic.ITEM_SMALL_KEY:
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
	var gale := "1" if state["items"].has(Dungeon3Logic.ITEM_GALE_SWITCH) else "0"
	var vane := "1" if state["items"].has(Dungeon3Logic.ITEM_VANE_WHEEL) else "0"
	return "%s|%s|%s|%s" % [",".join(collected), ",".join(locks), gale, vane]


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
		return Dungeon3Logic.ITEM_SMALL_KEY
	if item.is_boss_key:
		return Dungeon3Logic.ITEM_BOSS_KEY
	if item.is_dungeon_map:
		return Dungeon3Logic.ITEM_DUNGEON_MAP
	if item.is_wayfinder:
		return Dungeon3Logic.ITEM_WAYFINDER
	if item.galeleaf_fan:
		return Dungeon3Logic.ITEM_GALELEAF_FAN
	if item.vine_whip:
		return Dungeon3Logic.ITEM_VINE_WHIP
	if item.fire_projectile or item.ignites_fire:
		return Dungeon3Logic.ITEM_EMBERSEED
	if item.grants_max_health > 0:
		return Dungeon3Logic.ITEM_HEART_CONTAINER
	return Dungeon3Logic.ITEM_FILLER


static func _alias_item_id(raw: String) -> String:
	var text := raw.strip_edges().to_lower()
	if text.begins_with("res://"):
		text = text.get_file().get_basename()
	text = text.replace("-", "_").replace(" ", "_")
	match text:
		"small_key", "d3_small_key", "key":
			return Dungeon3Logic.ITEM_SMALL_KEY
		"boss_key", "d3_boss_key":
			return Dungeon3Logic.ITEM_BOSS_KEY
		"galeleaf_fan", "galeleaf":
			return Dungeon3Logic.ITEM_GALELEAF_FAN
		"dungeon_map", "d3_dungeon_map":
			return Dungeon3Logic.ITEM_DUNGEON_MAP
		"wayfinder", "d3_wayfinder":
			return Dungeon3Logic.ITEM_WAYFINDER
		"emberseed":
			return Dungeon3Logic.ITEM_EMBERSEED
		"vine_whip":
			return Dungeon3Logic.ITEM_VINE_WHIP
		"tide_pearl":
			return Dungeon3Logic.ITEM_TIDE_PEARL
		"thornbloom_bow":
			return Dungeon3Logic.ITEM_THORNBLOOM_BOW
		"heart_container":
			return Dungeon3Logic.ITEM_HEART_CONTAINER
		"filler", "currency", "currency_shard":
			return Dungeon3Logic.ITEM_FILLER
		_:
			return text if text != "" else ""
