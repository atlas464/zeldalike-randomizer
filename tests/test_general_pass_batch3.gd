extends "res://tests/assertions.gd"
## General hitbox pass batch 3: Vine Whip & Galeleaf Fan shape tests against
## target hurtboxes, and feet anchors on all enemies and breakable pods.

const Helpers := preload("res://tests/helpers.gd")


func _rect(shape_node: CollisionShape2D) -> Rect2:
	var r := shape_node.shape as RectangleShape2D
	return Rect2(shape_node.global_position - r.size * 0.5, r.size)


func test_every_enemy_and_pod_is_anchored_at_the_feet() -> void:
	var scenes := [
		"res://beetle.tscn",
		"res://bat.tscn",
		"res://enemy.tscn",
		"res://barkguard.tscn",
		"res://bramble_stalker.tscn",
		"res://gustwing.tscn",
		"res://lashvine.tscn",
		"res://rootbound_husk.tscn",
		"res://canopy_snapper.tscn",
		"res://vane_sentinel.tscn",
		"res://briarheart.tscn",
		"res://boughmother.tscn",
		"res://stormcrown_roc.tscn",
		"res://boss.tscn",
		"res://breakable_pod.tscn",
	]
	for path in scenes:
		Helpers.reset_run()
		var n := (load(path) as PackedScene).instantiate() as Node2D
		n.set_physics_process(false)
		n.global_position = Vector2(500, 500)
		tree.root.add_child(n)
		await Helpers.wait_frames(tree, 2)
		var body := _rect(n.get_node("CollisionShape2D"))
		assert_true(is_equal_approx(body.end.y, n.global_position.y), "%s body bottom edge %.1f sits on feet %.1f" % [path, body.end.y, n.global_position.y])
		Helpers.free_node(n)
		await Helpers.wait_frames(tree, 1)


func test_vine_whip_lash_uses_directed_rect_against_enemy_hurtbox() -> void:
	Helpers.reset_run()
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_central_hub.tscn")
	var p := scene.get_node("Player") as Player
	var b1 := scene.get_node("BeetleA") as Node2D
	var b2 := scene.get_node("BeetleB") as Node2D
	b1.set_physics_process(false)
	b2.set_physics_process(false)
	b1.set("contact_damage", 0)
	b2.set("contact_damage", 0)
	var whip := load("res://items/vine_whip.tres") as ItemData
	p.global_position = Vector2(600, 540)
	p.facing = Vector2.RIGHT
	p.facing_4 = Vector2.RIGHT
	# b1 is 260 px in front (hurtbox overlaps 288x96 lash); b2 is 150 px behind.
	b1.global_position = Vector2(860, 540)
	b2.global_position = Vector2(450, 540)
	await Helpers.wait_frames(tree, 2)
	var hp1: int = b1.get("health")
	var hp2: int = b2.get("health")
	VineWhip.use(p, whip)
	assert_true((not is_instance_valid(b1)) or int(b1.get("health")) < hp1, "VineWhip hits enemy inside 288x96 lash rect")
	assert_eq(int(b2.get("health")), hp2, "VineWhip does not hit enemy behind hero")
	scene.queue_free()
	await Helpers.wait_frames(tree, 2)


func test_galeleaf_fan_uses_directed_rect_against_enemy_hurtbox() -> void:
	Helpers.reset_run()
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_central_hub.tscn")
	var p := scene.get_node("Player") as Player
	var b1 := scene.get_node("BeetleA") as Node2D
	var b2 := scene.get_node("BeetleB") as Node2D
	b1.set_physics_process(false)
	b2.set_physics_process(false)
	b1.set("contact_damage", 0)
	b2.set("contact_damage", 0)
	var fan := load("res://items/galeleaf_fan.tres") as ItemData
	p.global_position = Vector2(600, 540)
	p.facing = Vector2.RIGHT
	p.facing_4 = Vector2.RIGHT
	# b1 is 300 px ahead (inside 24..384 gust); b2 is 200 px sideways off-lane.
	b1.global_position = Vector2(900, 540)
	b2.global_position = Vector2(800, 760)
	await Helpers.wait_frames(tree, 2)
	var x1_before := b1.global_position.x
	var x2_before := b2.global_position.x
	GaleleafFan.use(p, fan)
	assert_true(b1.global_position.x > x1_before + 100.0, "GaleleafFan pushes enemy overlapping gust rect")
	assert_true(is_equal_approx(b2.global_position.x, x2_before), "GaleleafFan ignores enemy outside gust rect")
	scene.queue_free()
	await Helpers.wait_frames(tree, 2)
