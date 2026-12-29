class_name PlacementVerify
extends RefCounted
## Confirms every room chest has a unique check id in the vanilla placement
## table, and that runtime lookup returns that table entry.
## Used by the headless verifier and the placement tests.

const ROOMS_DIR := "res://rooms"
const EXTRA_SCENES: PackedStringArray = ["res://main.tscn"]


static func room_paths() -> PackedStringArray:
	var paths := PackedStringArray()
	var dir := DirAccess.open(ROOMS_DIR)
	if dir == null:
		return paths
	dir.list_dir_begin()
	var name := dir.get_next()
	while name != "":
		if not dir.current_is_dir() and name.ends_with(".tscn"):
			paths.append("%s/%s" % [ROOMS_DIR, name])
		name = dir.get_next()
	dir.list_dir_end()
	for extra in EXTRA_SCENES:
		paths.append(extra)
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


## Every chest needs an explicit chest_id that exists in the vanilla table.
## Returns an empty array when they match.
static func vanilla_mismatches(table: PlacementTable = null) -> PackedStringArray:
	var problems := PackedStringArray()
	var vanilla := table if table != null else load(Game.VANILLA_PLACEMENT_PATH) as PlacementTable
	if vanilla == null:
		problems.append("vanilla placement table failed to load")
		return problems

	var seen: Dictionary = {}
	for path in room_paths():
		var packed := load(path) as PackedScene
		if packed == null:
			problems.append("could not load room %s" % path)
			continue
		var room := packed.instantiate()
		for chest in chests_in(room):
			var check_id := chest.chest_id
			if check_id == "":
				problems.append("%s chest %s has no chest_id" % [path, chest.name])
				continue
			if seen.has(check_id):
				problems.append("duplicate chest_id %s" % check_id)
			seen[check_id] = true
			if not vanilla.has_check(check_id):
				problems.append("%s is missing from the placement table" % check_id)
			elif vanilla.item_for(check_id) == null:
				problems.append("table check %s has no item" % check_id)
		room.free()

	for check_id in vanilla.check_ids():
		if not seen.has(check_id):
			problems.append("table check %s has no room chest" % check_id)

	return problems


## After rooms enter the tree, every chest should hold the table item.
static func runtime_mismatches() -> PackedStringArray:
	var problems := PackedStringArray()
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		problems.append("no SceneTree for runtime placement check")
		return problems

	for path in room_paths():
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
			if chest.is_open:
				continue
			var expected := Game.placed_item(chest.get_chest_id())
			if expected == null:
				problems.append("%s has no placement table entry" % chest.get_chest_id())
			elif not Game.same_item(chest.item, expected):
				problems.append("%s runtime item is %s, expected %s" % [
					chest.get_chest_id(), _item_path(chest.item), _item_path(expected)
				])
		tree.root.remove_child(room)
		room.free()
	return problems


static func report(problems: PackedStringArray) -> int:
	if problems.is_empty():
		print("vanilla placements match room chest contents")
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
