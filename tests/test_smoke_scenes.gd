extends "res://tests/assertions.gd"
## Every dungeon room, the overworld, and the title screen must load.

const Helpers := preload("res://tests/helpers.gd")

const EXTRA_SCENES: PackedStringArray = [
	"res://overworld.tscn",
	"res://title_screen.tscn",
]


func test_every_room_and_hub_scene_loads() -> void:
	var paths := _scene_paths()
	assert_true(paths.size() >= 15, "expected dungeon rooms plus overworld and title")
	for path in paths:
		var packed := load(path) as PackedScene
		assert_not_null(packed, "could not load %s" % path)
		if packed == null:
			continue
		var scene: Node = await Helpers.load_scene(tree, path)
		assert_not_null(scene, "%s did not become the current scene" % path)
		if scene == null:
			continue
		assert_eq(scene.scene_file_path, path)
		await Helpers.wait_frames(tree, 2)
		if path.ends_with("title_screen.tscn"):
			assert_not_null(scene.get_node_or_null("Canvas"), "title screen has a Canvas")
			assert_not_null(scene.get_script(), "title screen script failed to load")
		else:
			var player := scene.get_node_or_null("Player")
			assert_not_null(player, "%s is missing Player" % path)
			if player != null:
				assert_not_null(player.get_script(), "%s Player script failed to load" % path)


func _scene_paths() -> PackedStringArray:
	var paths: PackedStringArray = PackedStringArray()
	var dir := DirAccess.open("res://rooms")
	assert_not_null(dir, "rooms/ is missing")
	if dir != null:
		dir.list_dir_begin()
		var name := dir.get_next()
		while name != "":
			if not dir.current_is_dir() and name.ends_with(".tscn"):
				paths.append("res://rooms/%s" % name)
			name = dir.get_next()
		dir.list_dir_end()
	paths.sort()
	for extra in EXTRA_SCENES:
		paths.append(extra)
	return paths
