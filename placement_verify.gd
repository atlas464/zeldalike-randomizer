class_name PlacementVerify
extends RefCounted
## Confirms the vanilla placement table matches the items currently exported
## on Dungeon 1 chests, and that runtime lookup returns those same entries.
## Used by the headless verifier and the placement tests.

const ROOMS_DIR := "res://rooms"
const DUNGEON_1_PREFIX := "d1_"


## Scene-exported item on a chest, read before lookup overwrites it.
## Instantiating a room off-tree leaves Chest._ready uncalled.
static func scene_item(chest: Chest) -> ItemData:
	return chest.item if chest != null else null


static func dungeon_1_room_paths() -> PackedStringArray:
	var paths := PackedStringArray()
	var dir := DirAccess.open(ROOMS_DIR)
	if dir == null:
		return paths
	dir.list_dir_begin()
	var name := dir.get_next()
	while name != "":
		if not dir.current_is_dir() and name.begins_with(DUNGEON_1_PREFIX) and name.ends_with(".tscn"):
			paths.append("%s/%s" % [ROOMS_DIR, name])
		name = dir.get_next()
	dir.list_dir_end()
	paths.sort()
	return paths


static func chests_in(root: Node) -> Array[Chest]:
	var found: Array[Chest] = []
	_collect_chests(root, found)
	return found


static func _collect_chests(node: Node, found: Array[Chest]) -> void:
	if node is Chest:
		found.append(node as Chest)
	for child in node.get_children():
		_collect_chests(child, found)


## Compare vanilla table entries to the items exported on Dungeon 1 room scenes.
## Returns an empty array when they match.
static func vanilla_mismatches(table: PlacementTable = null) -> PackedStringArray:
	var problems := PackedStringArray()
	var vanilla := table if table != null else load(Game.VANILLA_PLACEMENT_PATH) as PlacementTable
	if vanilla == null:
		problems.append("vanilla placement table failed to load")
		return problems

	var seen: Dictionary = {}
	for path in dungeon_1_room_paths():
		var packed := load(path) as PackedScene
		if packed == null:
			problems.append("could not load room %s" % path)
			continue
		var room := packed.instantiate()
		for chest in chests_in(room):
			var check_id := chest.chest_id
			if check_id == "":
				problems.append("%s chest %s has an empty chest_id" % [path, chest.name])
				continue
			seen[check_id] = true
			var exported := scene_item(chest)
			if not vanilla.has_check(check_id):
				problems.append("%s is missing from the vanilla table (scene holds %s)" % [
					check_id, _item_path(exported)
				])
				continue
			var placed := vanilla.item_for(check_id)
			if not Game.same_item(placed, exported):
				problems.append("%s table holds %s but the scene exports %s" % [
					check_id, _item_path(placed), _item_path(exported)
				])
		room.free()

	for check_id in vanilla.check_ids():
		if not seen.has(check_id):
			problems.append("table check %s has no Dungeon 1 chest" % check_id)
		elif vanilla.item_for(check_id) == null:
			problems.append("table check %s has no item" % check_id)

	return problems


## After rooms enter the tree, every Dungeon 1 chest should hold the table item.
static func runtime_mismatches() -> PackedStringArray:
	var problems := PackedStringArray()
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		problems.append("no SceneTree for runtime placement check")
		return problems

	for path in dungeon_1_room_paths():
		var packed := load(path) as PackedScene
		if packed == null:
			problems.append("could not load room %s" % path)
			continue
		var room := packed.instantiate()
		tree.root.add_child(room)
		if not room.is_inside_tree():
			problems.append("could not add room %s to the tree" % path)
			room.free()
			continue
		for chest in chests_in(room):
			var check_id := chest.get_chest_id()
			var expected := Game.placed_item(check_id, null)
			if expected == null:
				problems.append("%s has no table entry at runtime" % check_id)
			elif chest.is_open:
				continue
			elif not Game.same_item(chest.item, expected):
				problems.append("%s runtime item is %s, table holds %s" % [
					check_id, _item_path(chest.item), _item_path(expected)
				])
		tree.root.remove_child(room)
		room.free()
	return problems


static func report(problems: PackedStringArray) -> int:
	if problems.is_empty():
		print("vanilla placements match Dungeon 1 chest contents")
		return 0
	printerr("vanilla placement mismatches:")
	for line in problems:
		printerr("  - %s" % line)
	return 1


static func _item_path(item: ItemData) -> String:
	if item == null:
		return "<none>"
	if item.resource_path != "":
		return item.resource_path
	return "<unsaved item>"
