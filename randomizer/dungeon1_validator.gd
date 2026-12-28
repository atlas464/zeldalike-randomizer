class_name Dungeon1Validator
extends RefCounted
## Reachability search and seed validator for Dungeon 1.
##
## Input is a check-id-to-item mapping so a placement table can call this
## without sharing types. Values may be logic item ids, ItemData rows, item
## resource paths, or a Dictionary with "item" / "id" / "item_id".
##
## The search tracks small keys, the Emberseed, and the Boss Key, treats the
## ledge drop as one-way, and leaves C2 checks closed until their later item
## is owned. Gameplay scenes and Game state are never read.
##
## validate() reports whether the boss reward is reachable and which checks
## are not. It does not accept or reject a seed; that choice stays with the
## caller. Seed validity is still an open decision in AGENTS.md.


## Validate a placement. Returns:
##   beatable: boss reward reachable
##   boss_reward_reachable: same flag, named for callers that want it
##   unreachable_checks: check ids that cannot be collected
##   reachable_checks / reachable_rooms: ids collected or entered on some path
##   collected_items: logic item ids owned at the end of the fullest search
##   errors: unknown check ids or values that could not be read
##
## options:
##   starting_items: Array of extra items owned on dungeon entry
static func validate(placement: Dictionary, options: Dictionary = {}) -> Dictionary:
	var parsed := normalize_placement(placement)
	var start_items := _normalize_item_list(options.get("starting_items", []))
	var search := search_reachability(parsed["placement"], start_items)
	var unreachable := PackedStringArray()
	for check_id in Dungeon1Logic.all_check_ids():
		if not search["reachable_checks"].has(check_id):
			unreachable.append(check_id)
	var boss_ok: bool = search["reachable_checks"].has(Dungeon1Logic.BOSS_REWARD_CHECK)
	return {
		"beatable": boss_ok,
		"boss_reward_reachable": boss_ok,
		"unreachable_checks": unreachable,
		"reachable_checks": _keys_as_strings(search["reachable_checks"]),
		"reachable_rooms": _keys_as_strings(search["reachable_rooms"]),
		"collected_items": search["collected_items"],
		"errors": parsed["errors"],
	}


## Flood-and-collect search. Branches when more than one closed lock is
## reachable and fewer keys remain than locks, then unions the results.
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
		for gate in Dungeon1Logic.GATES:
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


## Convert a placement table into check id -> logic item id.
## Unknown checks and unreadable values are listed in errors; missing
## placeable checks default to filler so a partial table can still be scored.
static func normalize_placement(placement: Dictionary) -> Dictionary:
	var normalized := {}
	var errors := PackedStringArray()
	for check_id in Dungeon1Logic.placeable_check_ids():
		normalized[check_id] = Dungeon1Logic.ITEM_FILLER
	for raw_id in placement.keys():
		var check_id := str(raw_id)
		if Dungeon1Logic.check_by_id(check_id).is_empty():
			errors.append("unknown check: %s" % check_id)
			continue
		if not bool(Dungeon1Logic.check_by_id(check_id).get("placeable", false)):
			# Boss reward and other non-placeable checks are ignored as slots.
			continue
		var item_id := normalize_item(placement[raw_id])
		if item_id == "":
			errors.append("unreadable item at %s" % check_id)
			normalized[check_id] = Dungeon1Logic.ITEM_FILLER
		else:
			normalized[check_id] = item_id
	return {"placement": normalized, "errors": errors}


## Map a placement value onto a logic item id. Empty string means unread.
static func normalize_item(value: Variant) -> String:
	if value == null:
		return Dungeon1Logic.ITEM_FILLER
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
		return Dungeon1Logic.ITEM_FILLER
	if text.begins_with("res://") and ResourceLoader.exists(text):
		var loaded := load(text)
		if loaded is ItemData:
			return _item_from_data(loaded as ItemData)
	return _alias_item_id(text)


## Spec rules for local key shuffle (docs/DUNGEON_1.md). Empty means the
## key slots match those rules. This is a placement check for a shuffler;
## validate() still scores reachability on its own and does not reject seeds.
static func local_key_shuffle_violations(placement: Dictionary) -> PackedStringArray:
	var parsed := normalize_placement(placement)
	var table: Dictionary = parsed["placement"]
	var violations := PackedStringArray()
	var small_key_checks := PackedStringArray()
	var boss_key_checks := PackedStringArray()
	for check_id in Dungeon1Logic.placeable_check_ids():
		var item_id := str(table.get(check_id, Dungeon1Logic.ITEM_FILLER))
		if item_id == Dungeon1Logic.ITEM_SMALL_KEY:
			small_key_checks.append(check_id)
		elif item_id == Dungeon1Logic.ITEM_BOSS_KEY:
			boss_key_checks.append(check_id)
	if small_key_checks.size() != 2:
		violations.append("local key shuffle needs exactly 2 small keys in Dungeon 1 checks")
	if boss_key_checks.size() != 1:
		violations.append("local key shuffle needs exactly 1 Boss Key in a Dungeon 1 check")
	var sword_only_keys := 0
	for check_id in small_key_checks:
		if Dungeon1Logic.C2_CHECKS.has(check_id) or check_id == "d1_bosskey_boss_key":
			violations.append("small key cannot sit in %s" % check_id)
		elif not Dungeon1Logic.PRE_LOCK_2_CHECKS.has(check_id):
			violations.append("small key in %s is not reachable before Lock 2" % check_id)
		if Dungeon1Logic.SWORD_ONLY_CHECKS.has(check_id):
			sword_only_keys += 1
	if small_key_checks.size() == 2 and sword_only_keys < 1:
		violations.append("at least one small key must sit in a sword-only check")
	for check_id in boss_key_checks:
		if Dungeon1Logic.C2_CHECKS.has(check_id):
			violations.append("Boss Key in %s is not reachable with Lock 1, Emberseed, and Lock 2" % check_id)
	return violations


static func is_local_key_shuffle(placement: Dictionary) -> bool:
	return local_key_shuffle_violations(placement).is_empty()


static func _initial_state(starting_items: Array) -> Dictionary:
	var items := {}
	var small_keys := 0
	for raw in starting_items:
		var item_id := normalize_item(raw)
		if item_id == "" or item_id == Dungeon1Logic.ITEM_FILLER:
			continue
		if item_id == Dungeon1Logic.ITEM_SMALL_KEY:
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
		for check in Dungeon1Logic.CHECKS:
			var check_id := str(check["id"])
			if next["collected"].has(check_id):
				continue
			if not next["rooms"].has(str(check["room"])):
				continue
			if not _has_required_items(next, check.get("requires_items", [])):
				continue
			next["collected"][check_id] = true
			progressed = true
			if bool(check.get("placeable", false)):
				_grant_item(next, str(placement.get(check_id, Dungeon1Logic.ITEM_FILLER)))
			else:
				_grant_item(next, str(check.get("vanilla", Dungeon1Logic.ITEM_FILLER)))
	return next


static func _flood_rooms(state: Dictionary) -> Dictionary:
	var rooms := {Dungeon1Logic.START_ROOM: true}
	var queue: Array[String] = [Dungeon1Logic.START_ROOM]
	while not queue.is_empty():
		var room_id: String = queue.pop_back()
		for gate in Dungeon1Logic.linked_gates(room_id):
			if not _can_traverse(state, gate, room_id):
				continue
			var dest := Dungeon1Logic.other_room(gate, room_id)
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
		"fire":
			return state["items"].has(Dungeon1Logic.ITEM_EMBERSEED)
		"boss":
			return state["items"].has(Dungeon1Logic.ITEM_BOSS_KEY)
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
	if item_id == "" or item_id == Dungeon1Logic.ITEM_FILLER:
		return
	if item_id == Dungeon1Logic.ITEM_SMALL_KEY:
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
	return "%s|%s" % [",".join(collected), ",".join(locks)]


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
		return Dungeon1Logic.ITEM_SMALL_KEY
	if item.is_boss_key:
		return Dungeon1Logic.ITEM_BOSS_KEY
	if item.is_dungeon_map:
		return Dungeon1Logic.ITEM_DUNGEON_MAP
	if item.is_wayfinder:
		return Dungeon1Logic.ITEM_WAYFINDER
	if item.fire_projectile or item.ignites_fire:
		return Dungeon1Logic.ITEM_EMBERSEED
	if item.grants_max_health > 0:
		return Dungeon1Logic.ITEM_HEART_CONTAINER
	var from_path := _alias_item_id(item.resource_path)
	if from_path != "":
		return from_path
	return Dungeon1Logic.ITEM_FILLER


static func _alias_item_id(raw: String) -> String:
	var text := raw.strip_edges().to_lower()
	if text.begins_with("res://"):
		text = text.get_file().get_basename()
	text = text.replace("-", "_").replace(" ", "_")
	match text:
		"small_key", "smallkey", "key", "key_1", "key_2", "key1", "key2", "d1_small_key":
			return Dungeon1Logic.ITEM_SMALL_KEY
		"boss_key", "bosskey", "big_key", "bigkey", "d1_boss_key":
			return Dungeon1Logic.ITEM_BOSS_KEY
		"emberseed", "ember_seed", "d1_emberseed":
			return Dungeon1Logic.ITEM_EMBERSEED
		"dungeon_map", "dungeonmap", "map", "d1_dungeon_map":
			return Dungeon1Logic.ITEM_DUNGEON_MAP
		"wayfinder", "d1_wayfinder":
			return Dungeon1Logic.ITEM_WAYFINDER
		"burrow_form", "burrowform", "burrow":
			return Dungeon1Logic.ITEM_BURROW_FORM
		"galeleaf_fan", "galeleaf", "galeleaf_fan_item", "fan":
			return Dungeon1Logic.ITEM_GALELEAF_FAN
		"vine_whip", "vinewhip", "whip":
			return Dungeon1Logic.ITEM_VINE_WHIP
		"heart_container", "heartcontainer", "boss_reward":
			return Dungeon1Logic.ITEM_HEART_CONTAINER
		"filler", "optional", "optional_check", "optional_bonus", "currency", "currency_shard", "nothing", "none":
			return Dungeon1Logic.ITEM_FILLER
		_:
			# Unknown ids stay as written so a later item table can pass
			# dungeon-2+ names through starting_items without being dropped.
			if text.is_valid_identifier() or text.contains("_"):
				return text
			return ""
