extends "res://tests/assertions.gd"
## The physical Boss Antechamber must enforce both switches before the boss.

const STEP := 4

func test_boss_door_needs_both_bridge_and_seal() -> void:
	for state in range(4):
		Game.reset_run()
		Game.arrival_marker = ""
		Game.gale_switch_spun = (state & 1) != 0
		Game.vane_wheel_spun = (state & 2) != 0
		var room := (load("res://rooms/d3_boss_antechamber.tscn") as PackedScene).instantiate() as Node2D
		for child in room.get_children():
			if child is Door:
				(child as Door).target_scene_path = ""
		# Use a separate physics world so scenes left by earlier tests cannot interfere.
		var world := SubViewport.new()
		tree.root.add_child(world)
		world.world_2d = World2D.new()
		world.add_child(room)
		await tree.physics_frame
		await tree.physics_frame
		var player := room.get_node("Player") as CharacterBody2D
		player.set_physics_process(false)
		var label := "bridge=%s seal=%s" % [Game.gale_switch_spun, Game.vane_wheel_spun]
		var start: Vector2 = room.get_node("FromSouth").position
		var reached := _reachable(player, start)
		var crossed_bridge := false
		var crossed_seal := false
		for q: Vector2 in reached:
			if q.y < 56.0:
				crossed_bridge = true
			if q.y <= 24.0:
				crossed_seal = true
		assert_eq(crossed_bridge, Game.gale_switch_spun, label + ": bridge access")
		assert_eq(crossed_seal, state == 3, label + ": boss door access")
		assert_true(_near(reached, Vector2(24, 88)) or _near(reached, Vector2(24, 92)), label + ": west door remains accessible")
		if state == 3:
			var back: Vector2 = room.get_node("FromNorth").position
			assert_true(reached.has(back), "arrival from the boss is reachable")
		world.queue_free()
		await tree.physics_frame
		await tree.process_frame
	Game.reset_run()


func _near(reached: Dictionary, p: Vector2) -> bool:
	for q: Vector2 in reached:
		if q.distance_to(p) <= 12.0:
			return true
	return false


func _reachable(player: CharacterBody2D, start: Vector2) -> Dictionary:
	var seen := {start: true}
	var queue: Array[Vector2] = [start]
	var index := 0
	var directions: Array[Vector2] = [Vector2(STEP, 0), Vector2(-STEP, 0), Vector2(0, STEP), Vector2(0, -STEP)]
	while index < queue.size():
		var current := queue[index]
		index += 1
		for direction in directions:
			var next := current + direction
			if next.x < 16 or next.x > 304 or next.y < 12 or next.y > 160 or seen.has(next):
				continue
			if player.test_move(Transform2D(0.0, current), direction):
				continue
			seen[next] = true
			queue.append(next)
	return seen
