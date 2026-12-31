class_name DebugCatalog
extends RefCounted
## Discovers rooms, overworld screens, item-table entries, dungeon ids, and
## persistent flags for the debug tools. New files under rooms/, items/, or
## overworld/ show up without a code change.

const ROOMS_DIR := "res://rooms"
const ITEMS_DIR := "res://items"
const OVERWORLD_DIR := "res://overworld"
const OVERWORLD_SCENE := "res://overworld.tscn"
const CANOPY_SWITCH_FLAG := "d2_canopy_switch"
const UPPER_VANE_FLAG := "d3_vane_wheel"
const WORLD_LAYER := 1
const ONE_HIT_DAMAGE := 999

const PREFERRED_SPAWNS: PackedStringArray = [
	"FromSouth",
	"FromCave",
	"FromCanopy",
	"FromNorth",
	"FromWest",
	"FromEast",
]


## Every warp target: rooms/*.tscn plus overworld screens, grouped later by
## dungeon_id. Each entry has path, room_id, dungeon_id, group, and spawns.
static func discover_rooms() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for path in room_scene_paths():
		found.append(inspect_scene(path))
	return found


static func room_scene_paths() -> PackedStringArray:
	var paths := PackedStringArray()
	_append_tscn_in(ROOMS_DIR, paths)
	if ResourceLoader.exists(OVERWORLD_SCENE):
		paths.append(OVERWORLD_SCENE)
	_append_tscn_in(OVERWORLD_DIR, paths)
	_append_root_overworld_scenes(paths)
	paths.sort()
	return paths


static func inspect_scene(path: String) -> Dictionary:
	var info := {
		"path": path,
		"room_id": path.get_file().get_basename(),
		"dungeon_id": "dungeon_1",
		"group": "dungeon_1",
		"spawns": PackedStringArray(),
	}
	var packed := load(path) as PackedScene
	if packed == null:
		info["group"] = _group_for(path, str(info["dungeon_id"]))
		return info
	var scene := packed.instantiate()
	if scene == null:
		info["group"] = _group_for(path, str(info["dungeon_id"]))
		return info
	if "room_id" in scene and str(scene.get("room_id")) != "":
		info["room_id"] = str(scene.get("room_id"))
	if "dungeon_id" in scene and str(scene.get("dungeon_id")) != "":
		info["dungeon_id"] = str(scene.get("dungeon_id"))
	info["spawns"] = spawn_markers_in(scene)
	info["group"] = _group_for(path, str(info["dungeon_id"]))
	scene.free()
	return info


static func spawn_markers_in(scene: Node) -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	if scene == null:
		return names
	for child in scene.get_children():
		if child is Marker2D and String(child.name).begins_with("From"):
			names.append(String(child.name))
	names.sort()
	return names


static func default_spawn(spawns: PackedStringArray) -> String:
	for preferred in PREFERRED_SPAWNS:
		if spawns.has(preferred):
			return preferred
	if not spawns.is_empty():
		return spawns[0]
	return ""


static func facing_for_marker(marker: String) -> Vector2:
	match marker:
		"FromSouth":
			return Vector2.UP
		"FromCave":
			return OverworldEntrances.arrival_facing(1)
		"FromCanopy":
			return OverworldEntrances.arrival_facing(2)
		"FromShrine":
			return OverworldEntrances.arrival_facing(3)
		"FromNorth":
			return Vector2.DOWN
		"FromEast":
			return Vector2.LEFT
		"FromWest":
			return Vector2.RIGHT
		"FromLedge":
			return Vector2.LEFT
		_:
			return Vector2.ZERO


## Change scenes the same way a doorway does, so room.gd sets dungeon_id,
## Game records the visit, and music follows the new scene path.
static func warp_to(tree: SceneTree, scene_path: String, marker: String = "") -> bool:
	if tree == null or scene_path == "" or not ResourceLoader.exists(scene_path):
		return false
	var game := _game()
	if game == null:
		return false
	var scene := tree.current_scene
	if scene != null:
		var player := scene.get_node_or_null("Player") as Player
		if player != null:
			game.remember_equipment(player)
	var spawn := marker
	if spawn == "":
		spawn = default_spawn(inspect_scene(scene_path).get("spawns", PackedStringArray()))
	game.arrival_marker = spawn
	game.arrival_facing = facing_for_marker(spawn)
	tree.paused = false
	tree.call_deferred("change_scene_to_file", scene_path)
	return true


static func item_paths() -> PackedStringArray:
	var paths := PackedStringArray()
	_append_tres_in(ITEMS_DIR, paths)
	paths.sort()
	return paths


static func load_items() -> Array[ItemData]:
	var items: Array[ItemData] = []
	for path in item_paths():
		var item := load(path) as ItemData
		if item != null:
			items.append(item)
	return items


static func dungeon_ids() -> PackedStringArray:
	var seen: Dictionary = {}
	for room in discover_rooms():
		var group := str(room.get("group", ""))
		if group != "" and group != "overworld":
			seen[group] = true
		var dungeon_id := str(room.get("dungeon_id", ""))
		if dungeon_id != "":
			seen[dungeon_id] = true
	for item in load_items():
		if item.dungeon_id != "":
			seen[item.dungeon_id] = true
	var game := _game()
	if game != null:
		for key in game.small_keys_by_dungeon.keys():
			seen[str(key)] = true
		for key in game.dungeon_maps.keys():
			seen[str(key)] = true
		for key in game.wayfinders.keys():
			seen[str(key)] = true
		for key in game.boss_keys.keys():
			seen[str(key)] = true
		if str(game.current_dungeon_id) != "":
			seen[str(game.current_dungeon_id)] = true
	var ids: PackedStringArray = PackedStringArray()
	for key in seen.keys():
		ids.append(str(key))
	ids.sort()
	return ids


static func item_owned(item: ItemData) -> bool:
	var game := _game()
	if game == null or item == null:
		return false
	if item.is_small_key:
		return game.get_small_keys(item.dungeon_id) > 0
	if item.is_dungeon_map:
		return game.has_dungeon_map(item.dungeon_id)
	if item.is_wayfinder:
		return game.has_wayfinder(item.dungeon_id)
	if item.is_boss_key:
		return game.has_boss_key(item.dungeon_id)
	if item.grants_max_health > 0 and not item.equippable:
		return game.player_max_health > 6
	if item.grants_currency != 0 and not item.equippable and not item.is_small_key:
		return false
	if item.grants_health > 0 and not item.equippable:
		return false
	return game.has_item(item)


static func grant_item(item: ItemData) -> void:
	var game := _game()
	if game == null or item == null:
		return
	var player := _player()
	game.collect_item(item, player)


static func revoke_item(item: ItemData) -> void:
	var game := _game()
	if game == null or item == null:
		return
	if item.is_small_key:
		_set_small_keys(item.dungeon_id, 0)
		return
	if item.is_boss_key:
		game.boss_keys.erase(game.resolve_dungeon_id(item.dungeon_id))
		game.owned_paths.erase(_owned_key(item))
		game.dungeon_items_changed.emit()
		return
	if item.is_dungeon_map:
		game.dungeon_maps.erase(game.resolve_dungeon_id(item.dungeon_id))
		game.owned_paths.erase(_owned_key(item))
		game.dungeon_items_changed.emit()
		return
	if item.is_wayfinder:
		game.wayfinders.erase(game.resolve_dungeon_id(item.dungeon_id))
		game.owned_paths.erase(_owned_key(item))
		game.dungeon_items_changed.emit()
		return
	if item.grants_max_health > 0:
		game.player_max_health = maxi(game.player_max_health - item.grants_max_health, 2)
		game.player_health = mini(game.player_health, game.player_max_health)
		game.health_changed.emit(game.player_health, game.player_max_health)
	if item.grants_currency != 0:
		game.add_currency(-item.grants_currency)
	if item.equippable:
		_remove_collected(item.resource_path)
		if game.equipped_path == item.resource_path:
			game.equip(null)
		else:
			game.equipment_changed.emit(game.equipped_item())
	elif game.owned_paths.has(item.resource_path):
		game.owned_paths.erase(item.resource_path)


static func toggle_item(item: ItemData) -> void:
	if item == null:
		return
	if item.is_small_key:
		grant_item(item)
		return
	if item.grants_currency != 0 and not item.equippable and not item.is_small_key:
		grant_item(item)
		return
	if item.grants_health > 0 and not item.equippable and item.grants_max_health <= 0:
		grant_item(item)
		return
	if item_owned(item):
		revoke_item(item)
	else:
		grant_item(item)


static func set_small_keys(dungeon_id: String, count: int) -> void:
	_set_small_keys(dungeon_id, count)


static func toggle_dungeon_map(dungeon_id: String) -> void:
	var game := _game()
	if game == null:
		return
	if game.has_dungeon_map(dungeon_id):
		game.dungeon_maps.erase(game.resolve_dungeon_id(dungeon_id))
		_erase_owned_flag(game, "is_dungeon_map", dungeon_id)
		game.dungeon_items_changed.emit()
	else:
		game.grant_dungeon_map(dungeon_id)
		_grant_matching_item(game, "is_dungeon_map", dungeon_id)


static func toggle_wayfinder(dungeon_id: String) -> void:
	var game := _game()
	if game == null:
		return
	if game.has_wayfinder(dungeon_id):
		game.wayfinders.erase(game.resolve_dungeon_id(dungeon_id))
		_erase_owned_flag(game, "is_wayfinder", dungeon_id)
		game.dungeon_items_changed.emit()
	else:
		game.grant_wayfinder(dungeon_id)
		_grant_matching_item(game, "is_wayfinder", dungeon_id)


static func toggle_boss_key(dungeon_id: String) -> void:
	var game := _game()
	if game == null:
		return
	if game.has_boss_key(dungeon_id):
		game.boss_keys.erase(game.resolve_dungeon_id(dungeon_id))
		_erase_owned_flag(game, "is_boss_key", dungeon_id)
		game.dungeon_items_changed.emit()
	else:
		game.grant_boss_key(dungeon_id)
		_grant_matching_item(game, "is_boss_key", dungeon_id)


static func set_max_health(value: int) -> void:
	var game := _game()
	if game == null:
		return
	game.player_max_health = clampi(value, 2, game.MAX_HEALTH_CAP)
	game.player_health = mini(game.player_health, game.player_max_health)
	game.health_changed.emit(game.player_health, game.player_max_health)


static func refill_health() -> void:
	var game := _game()
	if game != null:
		game.restore_full_health()


static func set_currency(value: int) -> void:
	var game := _game()
	if game == null:
		return
	var next := clampi(value, 0, game.MAX_CURRENCY)
	var delta := next - int(game.currency)
	if delta != 0:
		game.add_currency(delta)


## Persistent flags the menu can toggle: Game fields plus every flag_id
## exported on a discovered scene.
static func discover_flags() -> Array[Dictionary]:
	var flags: Array[Dictionary] = [
		{"id": "switch_smashed", "kind": "switch_smashed", "label": "SWITCH SMASHED"},
		{"id": CANOPY_SWITCH_FLAG, "kind": "flag", "label": "CANOPY SWITCH"},
		{"id": UPPER_VANE_FLAG, "kind": "flag", "label": "UPPER VANE"},
	]
	var seen: Dictionary = {
		"switch_smashed": true,
		CANOPY_SWITCH_FLAG: true,
		UPPER_VANE_FLAG: true,
	}
	for path in room_scene_paths():
		_collect_flag_ids(path, flags, seen)
	var game := _game()
	if game != null:
		for key in game.room_flags.keys():
			var flag_id := str(key)
			if seen.has(flag_id):
				continue
			seen[flag_id] = true
			flags.append({"id": flag_id, "kind": "flag", "label": flag_id.to_upper()})
	return flags


static func flag_is_on(entry: Dictionary) -> bool:
	var game := _game()
	if game == null:
		return false
	if str(entry.get("kind", "")) == "switch_smashed":
		return bool(game.switch_smashed)
	return game.has_flag(str(entry.get("id", "")))


static func set_flag_on(entry: Dictionary, value: bool) -> void:
	var game := _game()
	if game == null:
		return
	if str(entry.get("kind", "")) == "switch_smashed":
		game.switch_smashed = value
		return
	game.set_flag(str(entry.get("id", "")), value)


static func chests_in(root: Node) -> Array[Chest]:
	var found: Array[Chest] = []
	_collect_chests(root, found)
	return found


static func _group_for(path: String, dungeon_id: String) -> String:
	if _is_overworld_path(path):
		return "overworld"
	return dungeon_id if dungeon_id != "" else "dungeon_1"


static func _is_overworld_path(path: String) -> bool:
	if path == OVERWORLD_SCENE:
		return true
	if path.begins_with(OVERWORLD_DIR + "/"):
		return true
	var file := path.get_file()
	return path.get_base_dir() == "res://" and file.begins_with("overworld") and file.ends_with(".tscn")


static func _append_tscn_in(dir_path: String, paths: PackedStringArray) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var name := dir.get_next()
	while name != "":
		if dir.current_is_dir() and not name.begins_with("."):
			_append_tscn_in("%s/%s" % [dir_path, name], paths)
		elif not dir.current_is_dir() and name.ends_with(".tscn"):
			paths.append("%s/%s" % [dir_path, name])
		name = dir.get_next()
	dir.list_dir_end()


static func _append_root_overworld_scenes(paths: PackedStringArray) -> void:
	var dir := DirAccess.open("res://")
	if dir == null:
		return
	dir.list_dir_begin()
	var name := dir.get_next()
	while name != "":
		if not dir.current_is_dir() and name.begins_with("overworld") and name.ends_with(".tscn"):
			var path := "res://%s" % name
			if not paths.has(path):
				paths.append(path)
		name = dir.get_next()
	dir.list_dir_end()


static func _append_tres_in(dir_path: String, paths: PackedStringArray) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var name := dir.get_next()
	while name != "":
		if not dir.current_is_dir() and name.ends_with(".tres"):
			paths.append("%s/%s" % [dir_path, name])
		name = dir.get_next()
	dir.list_dir_end()


static func _collect_flag_ids(path: String, flags: Array[Dictionary], seen: Dictionary) -> void:
	var packed := load(path) as PackedScene
	if packed == null:
		return
	var scene := packed.instantiate()
	if scene == null:
		return
	_collect_flag_ids_in(scene, flags, seen)
	scene.free()


static func _collect_flag_ids_in(node: Node, flags: Array[Dictionary], seen: Dictionary) -> void:
	if "flag_id" in node:
		var flag_id := str(node.get("flag_id"))
		if flag_id != "" and not seen.has(flag_id):
			seen[flag_id] = true
			flags.append({"id": flag_id, "kind": "flag", "label": flag_id.to_upper()})
	for child in node.get_children():
		_collect_flag_ids_in(child, flags, seen)


static func _collect_chests(node: Node, found: Array[Chest]) -> void:
	if node is Chest:
		found.append(node as Chest)
	for child in node.get_children():
		_collect_chests(child, found)


static func _set_small_keys(dungeon_id: String, count: int) -> void:
	var game := _game()
	if game == null:
		return
	var id: String = game.resolve_dungeon_id(dungeon_id)
	game.small_keys_by_dungeon[id] = maxi(count, 0)
	game.keys_changed.emit(game.get_small_keys())
	game.dungeon_items_changed.emit()


static func _remove_collected(path: String) -> void:
	var game := _game()
	if game == null or path == "":
		return
	var next := PackedStringArray()
	for entry in game.collected_paths:
		if str(entry) != path:
			next.append(str(entry))
	game.collected_paths = next


static func _owned_key(item: ItemData) -> String:
	var game := _game()
	if game == null or item == null:
		return ""
	if item.is_boss_key or item.is_dungeon_map or item.is_wayfinder:
		return "%s@%s" % [item.resource_path, game.resolve_dungeon_id(item.dungeon_id)]
	return item.resource_path


static func _erase_owned_flag(game: Node, field: String, dungeon_id: String) -> void:
	for item in load_items():
		if bool(item.get(field)) and game.resolve_dungeon_id(item.dungeon_id) == game.resolve_dungeon_id(dungeon_id):
			game.owned_paths.erase(_owned_key(item))


static func _grant_matching_item(game: Node, field: String, dungeon_id: String) -> void:
	for item in load_items():
		if bool(item.get(field)) and game.resolve_dungeon_id(item.dungeon_id) == game.resolve_dungeon_id(dungeon_id):
			game.owned_paths[_owned_key(item)] = true
			return


static func _game() -> Node:
	var loop := Engine.get_main_loop() as SceneTree
	if loop == null:
		return null
	return loop.root.get_node_or_null("Game")


static func _player() -> Player:
	var loop := Engine.get_main_loop() as SceneTree
	if loop == null or loop.current_scene == null:
		return null
	return loop.current_scene.get_node_or_null("Player") as Player
