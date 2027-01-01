extends "res://tests/assertions.gd"
## Door and entrance triggers line up with their doorway opening and only
## react when the hero moves into the doorway in its outward direction.

const Helpers := preload("res://tests/helpers.gd")
const TILE := 96.0
const MOVES := ["move_up", "move_down", "move_left", "move_right"]


func _corners(shape_node: CollisionShape2D) -> Array:
	var rect := shape_node.shape as RectangleShape2D
	var h := rect.size * 0.5
	var out: Array = []
	for o in [Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)]:
		out.append(shape_node.global_transform * o)
	return out


func _release_all() -> void:
	for a in MOVES:
		Input.action_release(a)


func _scene_paths() -> Array:
	var paths: Array = []
	for f in DirAccess.get_files_at("res://rooms"):
		if f.ends_with(".tscn"):
			paths.append("res://rooms/" + f)
	paths.append("res://overworld.tscn")
	return paths


func test_every_door_sense_matches_its_doorway_opening() -> void:
	var doors := 0
	for path in _scene_paths():
		var scene: Node = (load(path) as PackedScene).instantiate()
		tree.root.add_child(scene)
		await Helpers.wait_frames(tree, 2)
		for node in scene.find_children("*", "StaticBody2D", true, false):
			var door := node as Door
			if door == null:
				continue
			doors += 1
			var label := "%s/%s" % [str(path).get_file(), door.name]
			var block := door.get_node("Block") as CollisionShape2D
			var sense := door.get_node("Sense/CollisionShape2D") as CollisionShape2D
			var b := _corners(block)
			var s := _corners(sense)
			var worst := 0.0
			for i in 4:
				worst = maxf(worst, (b[i] as Vector2).distance_to(s[i]))
			assert_true(worst < 0.01, "%s sense matches the doorway block (off by %.2f px)" % [label, worst])
			var size := (sense.shape as RectangleShape2D).size
			assert_eq(size, Vector2(2.0 * TILE, TILE), "%s doorway is 2 tiles wide" % label)
			# Across the doorway the opening is exactly two tiles wide. (Side openings
			# are centred on y 540, and the room is 1080 px tall, so their edges sit
			# on half tiles; the width is what the grid rule fixes.)
			var quarter := fposmod(door.global_rotation, PI)
			if quarter < 0.001 or absf(quarter - PI) < 0.001 or absf(door.global_rotation) < 0.001:
				var xs: Array = []
				for c in s:
					if not xs.has(roundf((c as Vector2).x)):
						xs.append(roundf((c as Vector2).x))
				xs.sort()
				assert_eq(xs.size(), 2, "%s opening has two x edges" % label)
				if xs.size() == 2:
					assert_true(absf(float(xs[1]) - float(xs[0]) - 2.0 * TILE) < 0.01, "%s opening is two tiles wide" % label)
			elif absf(quarter - PI / 2.0) < 0.001:
				var ys: Array = []
				for c in s:
					if not ys.has(roundf((c as Vector2).y)):
						ys.append(roundf((c as Vector2).y))
				ys.sort()
				assert_eq(ys.size(), 2, "%s opening has two y edges" % label)
				if ys.size() == 2:
					assert_true(absf(float(ys[1]) - float(ys[0]) - 2.0 * TILE) < 0.01, "%s opening is two tiles wide" % label)
		scene.queue_free()
		await Helpers.wait_frames(tree, 1)
	assert_true(doors >= 100, "scanned every door (%d)" % doors)


func test_doors_ignore_a_standing_or_parallel_moving_hero() -> void:
	var door: Door = await Helpers.spawn_door(tree, "test_direction")
	var player: Player = await Helpers.spawn_player(tree)
	door.global_rotation = PI / 2.0  # east doorway, outward is right
	await Helpers.wait_frames(tree, 1)
	player.move_input = Vector2.ZERO
	assert_false(door.is_moving_into(player), "standing still does not enter")
	for v in [Vector2.UP, Vector2.DOWN, Vector2.LEFT]:
		player.move_input = v
		player.facing_4 = v
		assert_false(door.is_moving_into(player), "moving %s beside an east doorway does not enter" % v)
	player.move_input = Vector2.RIGHT
	player.facing_4 = Vector2.RIGHT
	assert_true(door.is_moving_into(player), "moving east enters an east doorway")
	for pair in [[0.0, Vector2.UP], [PI, Vector2.DOWN], [-PI / 2.0, Vector2.LEFT]]:
		door.global_rotation = pair[0]
		var out: Vector2 = pair[1]
		player.move_input = out
		player.facing_4 = out
		assert_true(door.is_moving_into(player), "moving %s enters that doorway" % out)
		player.move_input = -out
		player.facing_4 = -out
		assert_false(door.is_moving_into(player), "moving away does not enter")
	Helpers.free_node(door)
	Helpers.free_node(player)


func _walk(scene_path: String, door_name: String, start: Vector2, action: String, frames: int) -> String:
	Helpers.reset_run()
	_release_all()
	var scene: Node = await Helpers.load_scene(tree, scene_path)
	var player := scene.get_node("Player") as Player
	for e in tree.get_nodes_in_group("enemies"):
		e.set_physics_process(false)
	player.global_position = start
	await Helpers.wait_frames(tree, 2)
	Input.action_press(action)
	for i in frames:
		await tree.physics_frame
		if tree.current_scene != scene:
			break
	_release_all()
	var now := tree.current_scene.scene_file_path
	return now


func test_hugging_the_wall_past_an_east_door_does_not_enter_it() -> void:
	# d3_west_wind east door is open and leads to d3_hub. East wall inner face x 1824.
	var room := "res://rooms/d3_west_wind.tscn"
	for start_y in [760.0, 700.0]:
		var now := await _walk(room, "DoorEast", Vector2(1794, start_y), "move_up", 70)
		assert_eq(now, room, "walking north along the east wall from y %d stays in the room" % start_y)
	for start_y in [320.0, 380.0]:
		var now := await _walk(room, "DoorEast", Vector2(1794, start_y), "move_down", 70)
		assert_eq(now, room, "walking south along the east wall from y %d stays in the room" % start_y)
	var entered := await _walk(room, "DoorEast", Vector2(1700, 540), "move_right", 40)
	assert_eq(entered, "res://rooms/d3_hub.tscn", "walking east into the east doorway enters it")


func test_hugging_the_wall_past_a_west_door_does_not_enter_it() -> void:
	var room := "res://rooms/d1_central_hub.tscn"
	var now := await _walk(room, "DoorWest", Vector2(126, 760), "move_up", 70)
	assert_eq(now, room, "walking north along the west wall stays in the room")
	now = await _walk(room, "DoorWest", Vector2(126, 320), "move_down", 70)
	assert_eq(now, room, "walking south along the west wall stays in the room")
	var entered := await _walk(room, "DoorWest", Vector2(220, 540), "move_left", 40)
	assert_eq(entered, "res://rooms/d1_west_brazier.tscn", "walking west into the west doorway enters it")


func test_hugging_the_wall_past_north_and_south_doors_does_not_enter_them() -> void:
	var room := "res://rooms/d1_entrance.tscn"
	# North wall inner face y 96, hero feet stop at y 132. South inner face y 984.
	for start_x in [700.0, 1220.0]:
		var action := "move_right" if start_x < 960.0 else "move_left"
		var now := await _walk(room, "DoorNorth", Vector2(start_x, 132), action, 70)
		assert_eq(now, room, "walking along the north wall from x %d stays in the room" % start_x)
		now = await _walk(room, "DoorSouth", Vector2(start_x, 984), action, 70)
		assert_eq(now, room, "walking along the south wall from x %d stays in the room" % start_x)
	var up := await _walk(room, "DoorNorth", Vector2(960, 260), "move_up", 40)
	assert_eq(up, "res://rooms/d1_central_hub.tscn", "walking north into the north doorway enters it")
	var down := await _walk(room, "DoorSouth", Vector2(960, 860), "move_down", 40)
	assert_eq(down, "res://overworld.tscn", "walking south into the south doorway enters it")
