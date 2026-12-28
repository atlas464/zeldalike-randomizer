class_name SaveData
extends RefCounted
## Disk format for one run. Files live under user://saves/.
## Version 1 stores every run field Game keeps in memory, plus seed and
## shuffle_mode so a later randomizer can fill those in without a format break.
## Missing files and corrupt files are reported; they never raise.

const FORMAT_VERSION := 1
const SLOT_COUNT := 3
const DEFAULT_SEED := 0
const DEFAULT_SHUFFLE_MODE := "fixed"
const SAVE_DIR := "user://saves"
const META_FILE := "meta.json"

enum Status { MISSING, OK, CORRUPT }

var save_dir: String = SAVE_DIR


func _init(dir: String = SAVE_DIR) -> void:
	save_dir = dir if dir != "" else SAVE_DIR


func slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [save_dir, slot]


func meta_path() -> String:
	return "%s/%s" % [save_dir, META_FILE]


func is_valid_slot(slot: int) -> bool:
	return slot >= 0 and slot < SLOT_COUNT


## Reads one slot. status is MISSING, OK, or CORRUPT. data is filled only on OK.
func read_slot(slot: int) -> Dictionary:
	if not is_valid_slot(slot):
		return {"status": Status.CORRUPT, "data": {}, "error": "bad slot"}
	var path := slot_path(slot)
	if not FileAccess.file_exists(path):
		return {"status": Status.MISSING, "data": {}, "error": ""}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"status": Status.CORRUPT, "data": {}, "error": "unreadable"}
	var text := file.get_as_text()
	file.close()
	if text.strip_edges() == "":
		return {"status": Status.CORRUPT, "data": {}, "error": "empty"}
	var parsed: Variant = _parse_json(text)
	if parsed == null or typeof(parsed) != TYPE_DICTIONARY:
		return {"status": Status.CORRUPT, "data": {}, "error": "not json"}
	var checked := validate(parsed as Dictionary)
	if not checked["ok"]:
		return {"status": Status.CORRUPT, "data": {}, "error": str(checked["error"])}
	return {"status": Status.OK, "data": checked["data"], "error": ""}


## Writes one slot through a temp file so a crash cannot leave a half-written save.
func write_slot(slot: int, data: Dictionary) -> bool:
	if not is_valid_slot(slot):
		return false
	var checked := validate(data)
	if not checked["ok"]:
		return false
	if not _ensure_dir():
		return false
	var path := slot_path(slot)
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(checked["data"], "\t"))
	file.close()
	return _replace_file(tmp, path)


func delete_slot(slot: int) -> bool:
	if not is_valid_slot(slot):
		return false
	var path := slot_path(slot)
	if not FileAccess.file_exists(path):
		return true
	var dir := DirAccess.open(save_dir)
	if dir == null:
		return false
	return dir.remove(path.get_file()) == OK


func slot_status(slot: int) -> Status:
	return int(read_slot(slot)["status"]) as Status


func has_any_ok_slot() -> bool:
	for slot in SLOT_COUNT:
		if slot_status(slot) == Status.OK:
			return true
	return false


## Last slot the player saved or loaded. Falls back to the newest OK slot.
func last_slot() -> int:
	var meta := _read_meta()
	var stored := int(meta.get("last_slot", -1))
	if is_valid_slot(stored) and slot_status(stored) == Status.OK:
		return stored
	var newest := -1
	var newest_time := -1
	for slot in SLOT_COUNT:
		var result := read_slot(slot)
		if int(result["status"]) != Status.OK:
			continue
		var saved_at := int((result["data"] as Dictionary).get("saved_at", 0))
		if saved_at >= newest_time:
			newest_time = saved_at
			newest = slot
	return newest


func remember_last_slot(slot: int) -> void:
	if not is_valid_slot(slot):
		return
	if not _ensure_dir():
		return
	var meta := _read_meta()
	meta["last_slot"] = slot
	var path := meta_path()
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(meta, "\t"))
	file.close()
	_replace_file(tmp, path)


## Builds a complete save dictionary from loose fields, filling defaults.
func make_record(fields: Dictionary) -> Dictionary:
	var record := empty_record()
	for key in fields.keys():
		record[key] = fields[key]
	record["version"] = FORMAT_VERSION
	if not record.has("saved_at") or int(record.get("saved_at", 0)) <= 0:
		record["saved_at"] = int(Time.get_unix_time_from_system())
	var checked := validate(record)
	return checked["data"] if checked["ok"] else empty_record()


func empty_record() -> Dictionary:
	return {
		"version": FORMAT_VERSION,
		"seed": DEFAULT_SEED,
		"shuffle_mode": DEFAULT_SHUFFLE_MODE,
		"saved_at": 0,
		"scene_path": "res://overworld.tscn",
		"current_room_id": "",
		## Overworld grid id from docs/OVERWORLD.md, such as "D4". Empty until
		## the multi-screen overworld writes it. scene_path still names the file.
		"overworld_screen": "",
		## Hero position on the saved screen. Negative means "use the scene default".
		"player_x": -1.0,
		"player_y": -1.0,
		"current_dungeon_id": "dungeon_1",
		"equipped_path": "",
		"collected_paths": [],
		"owned_paths": {},
		"switch_smashed": false,
		"small_keys_by_dungeon": {},
		"dungeon_maps": {},
		"wayfinders": {},
		"boss_keys": {},
		"unlocked_doors": {},
		"opened_chests": {},
		"room_flags": {},
		"visited_rooms": {},
		"player_max_health": 6,
		"player_health": 6,
		"currency": 0,
		"defeated": {},
		## Unknown keys from a newer build land here so a later overworld or
		## randomizer can add fields without breaking this reader.
		"extras": {},
	}


## Returns {ok, data, error}. data is a sanitized copy when ok is true.
func validate(raw: Dictionary) -> Dictionary:
	if raw.is_empty():
		return {"ok": false, "data": {}, "error": "empty"}
	if not raw.has("version"):
		return {"ok": false, "data": {}, "error": "no version"}
	var version := _as_int(raw["version"], -1)
	if version < 1 or version > FORMAT_VERSION:
		return {"ok": false, "data": {}, "error": "bad version"}
	var data := empty_record()
	data["version"] = version
	data["seed"] = _as_int(raw.get("seed", DEFAULT_SEED), DEFAULT_SEED)
	var shuffle := str(raw.get("shuffle_mode", DEFAULT_SHUFFLE_MODE))
	data["shuffle_mode"] = shuffle if shuffle != "" else DEFAULT_SHUFFLE_MODE
	data["saved_at"] = maxi(_as_int(raw.get("saved_at", 0), 0), 0)
	data["scene_path"] = _as_scene_path(raw.get("scene_path", "res://overworld.tscn"))
	data["current_room_id"] = str(raw.get("current_room_id", ""))
	data["overworld_screen"] = str(raw.get("overworld_screen", ""))
	data["player_x"] = _as_float(raw.get("player_x", -1.0), -1.0)
	data["player_y"] = _as_float(raw.get("player_y", -1.0), -1.0)
	var dungeon_id := str(raw.get("current_dungeon_id", "dungeon_1"))
	data["current_dungeon_id"] = dungeon_id if dungeon_id != "" else "dungeon_1"
	data["equipped_path"] = str(raw.get("equipped_path", ""))
	var collected := _as_string_array(raw.get("collected_paths", []))
	if collected.is_empty() and raw.has("collected_paths") and not _is_string_list(raw["collected_paths"]):
		return {"ok": false, "data": {}, "error": "collected_paths"}
	data["collected_paths"] = collected
	var owned := _as_bool_dict(raw.get("owned_paths", {}))
	if owned.is_empty() and raw.has("owned_paths") and typeof(raw["owned_paths"]) != TYPE_DICTIONARY:
		return {"ok": false, "data": {}, "error": "owned_paths"}
	data["owned_paths"] = owned
	data["switch_smashed"] = bool(raw.get("switch_smashed", false))
	var keys := _as_int_dict(raw.get("small_keys_by_dungeon", {}))
	if keys.is_empty() and raw.has("small_keys_by_dungeon") and typeof(raw["small_keys_by_dungeon"]) != TYPE_DICTIONARY:
		return {"ok": false, "data": {}, "error": "small_keys_by_dungeon"}
	data["small_keys_by_dungeon"] = keys
	for flag_key in ["dungeon_maps", "wayfinders", "boss_keys", "unlocked_doors", "opened_chests", "room_flags", "visited_rooms", "defeated"]:
		var flags := _as_bool_dict(raw.get(flag_key, {}))
		if flags.is_empty() and raw.has(flag_key) and typeof(raw[flag_key]) != TYPE_DICTIONARY:
			return {"ok": false, "data": {}, "error": flag_key}
		data[flag_key] = flags
	var max_health := clampi(_as_int(raw.get("player_max_health", 6), 6), 2, 40)
	var health := clampi(_as_int(raw.get("player_health", max_health), max_health), 0, max_health)
	data["player_max_health"] = max_health
	data["player_health"] = health
	data["currency"] = clampi(_as_int(raw.get("currency", 0), 0), 0, 999)
	data["extras"] = _collect_extras(raw)
	return {"ok": true, "data": data, "error": ""}


func _collect_extras(raw: Dictionary) -> Dictionary:
	var extras := {}
	if typeof(raw.get("extras", {})) == TYPE_DICTIONARY:
		extras = (raw["extras"] as Dictionary).duplicate(true)
	var known := empty_record()
	for key in raw.keys():
		var name := str(key)
		if name == "" or known.has(name) or name == "extras":
			continue
		extras[name] = raw[key]
	return extras


func _as_scene_path(value: Variant) -> String:
	var path := str(value)
	# Any project scene is allowed, including future overworld screens that are
	# not named overworld.tscn (docs/OVERWORLD.md). Missing files fall back.
	if path.begins_with("res://") and path.ends_with(".tscn") and ResourceLoader.exists(path):
		return path
	return "res://overworld.tscn"


func _parse_json(text: String) -> Variant:
	var json := JSON.new()
	if json.parse(text) != OK:
		return null
	return json.data


func _as_float(value: Variant, fallback: float) -> float:
	match typeof(value):
		TYPE_FLOAT, TYPE_INT:
			return float(value)
		TYPE_STRING:
			if str(value).is_valid_float():
				return float(str(value))
			return fallback
		_:
			return fallback


func _as_int(value: Variant, fallback: int) -> int:
	match typeof(value):
		TYPE_INT:
			return int(value)
		TYPE_FLOAT:
			return int(value)
		TYPE_STRING:
			if str(value).is_valid_int():
				return int(str(value))
			return fallback
		_:
			return fallback


func _is_string_list(value: Variant) -> bool:
	if typeof(value) == TYPE_PACKED_STRING_ARRAY:
		return true
	if typeof(value) != TYPE_ARRAY:
		return false
	for entry in value as Array:
		if typeof(entry) != TYPE_STRING:
			return false
	return true


func _as_string_array(value: Variant) -> Array:
	var out: Array = []
	if typeof(value) == TYPE_PACKED_STRING_ARRAY:
		for entry in value as PackedStringArray:
			if entry != "":
				out.append(entry)
		return out
	if typeof(value) != TYPE_ARRAY:
		return out
	for entry in value as Array:
		if typeof(entry) == TYPE_STRING and str(entry) != "":
			out.append(str(entry))
	return out


func _as_bool_dict(value: Variant) -> Dictionary:
	var out := {}
	if typeof(value) != TYPE_DICTIONARY:
		return out
	for key in (value as Dictionary).keys():
		var name := str(key)
		if name == "":
			continue
		if bool((value as Dictionary)[key]):
			out[name] = true
	return out


func _as_int_dict(value: Variant) -> Dictionary:
	var out := {}
	if typeof(value) != TYPE_DICTIONARY:
		return out
	for key in (value as Dictionary).keys():
		var name := str(key)
		if name == "":
			continue
		out[name] = maxi(_as_int((value as Dictionary)[key], 0), 0)
	return out


func _ensure_dir() -> bool:
	var abs_dir := ProjectSettings.globalize_path(save_dir)
	if DirAccess.dir_exists_absolute(abs_dir):
		return true
	var err := DirAccess.make_dir_recursive_absolute(abs_dir)
	return err == OK or DirAccess.dir_exists_absolute(abs_dir)


func _replace_file(tmp: String, path: String) -> bool:
	var dir := DirAccess.open(save_dir)
	if dir == null:
		return false
	if FileAccess.file_exists(path):
		if dir.remove(path.get_file()) != OK:
			return false
	return dir.rename(tmp.get_file(), path.get_file()) == OK


func _read_meta() -> Dictionary:
	var path := meta_path()
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = _parse_json(file.get_as_text())
	file.close()
	if parsed == null or typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed as Dictionary
