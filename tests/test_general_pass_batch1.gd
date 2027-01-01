extends "res://tests/assertions.gd"
## General hitbox pass batch 1: contact = hurtbox, thorn gap & briar sweep
## hurtbox tests, data-driven hammer, boss hurtboxes, pickup layer, equal
## side/vertical sword reach.

const Helpers := preload("res://tests/helpers.gd")
const HUB := "res://rooms/d1_central_hub.tscn"


func _rect(shape_node: CollisionShape2D) -> Rect2:
	var r := shape_node.shape as RectangleShape2D
	return Rect2(shape_node.global_position - r.size * 0.5, r.size)


func _hub() -> Node:
	Helpers.reset_run()
	var scene: Node = await Helpers.load_scene(tree, HUB)
	for e in tree.get_nodes_in_group("enemies"):
		e.set_physics_process(false)
	return scene


func test_enemy_contact_boxes_match_their_hurtboxes() -> void:
	var scenes := [
		"res://beetle.tscn",
		"res://bat.tscn",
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
	]
	for path in scenes:
		Helpers.reset_run()
		var enemy := (load(path) as PackedScene).instantiate() as Node2D
		enemy.set_physics_process(false)
		tree.root.add_child(enemy)
		await Helpers.wait_frames(tree, 2)
		var hurt_shape := enemy.get_node_or_null("Hurtbox/CollisionShape2D") as CollisionShape2D
		var contact := enemy.get_node_or_null("ContactDamage") as Area2D
		assert_not_null(hurt_shape, "%s has Hurtbox shape" % path)
		assert_not_null(contact, "%s has ContactDamage" % path)
		if hurt_shape != null and contact != null and contact.get_child_count() > 0:
			var c_shape := contact.get_child(0) as CollisionShape2D
			assert_eq(contact.collision_mask, PlayerHurtbox.LAYER, "%s contact scans player_hurtbox" % path)
			assert_eq((c_shape.shape as RectangleShape2D).size, (hurt_shape.shape as RectangleShape2D).size, "%s contact size matches hurtbox" % path)
		Helpers.free_node(enemy)
		await Helpers.wait_frames(tree, 1)


func test_thorn_gap_tests_player_hurtbox_layer() -> void:
	Helpers.reset_run()
	var gap := (load("res://thorn_gap.tscn") as PackedScene).instantiate() as ThornGap
	gap.global_position = Vector2(960, 540)
	tree.root.add_child(gap)
	await Helpers.wait_frames(tree, 2)
	assert_eq(gap.collision_mask, PlayerHurtbox.LAYER, "thorn gap scans player_hurtbox")
	Helpers.free_node(gap)


func test_briar_sweep_has_attack_shape_and_hits_hurtbox_when_feet_are_outside() -> void:
	var scene := await _hub()
	var p := scene.get_node("Player") as Player
	for e in tree.get_nodes_in_group("enemies"):
		e.queue_free()
	Game.player_health = 6
	# Hero feet at (960, 600); hurtbox covers y 528..600.
	p.global_position = Vector2(700, 600)
	var sweep := BriarSweep.new()
	sweep.global_position = Vector2(450, 500)
	sweep.rotation = 0.0
	sweep.reach = 500.0
	sweep.thickness = 96.0  # spans y 452..548: overlaps hurtbox top (528..548), misses feet (600)
	sweep.warn_time = 0.05
	sweep.active_time = 0.2
	scene.add_child(sweep)
	await Helpers.wait_frames(tree, 1)
	var hitbox := sweep.get_node_or_null("AttackHitbox") as Area2D
	assert_not_null(hitbox, "BriarSweep has AttackHitbox")
	if hitbox != null:
		assert_eq(hitbox.collision_mask, PlayerHurtbox.LAYER, "BriarSweep tests player_hurtbox")
		assert_false(hitbox.monitoring, "BriarSweep hitbox is off during warning")
	for i in 120:
		await tree.physics_frame
		if Game.player_health < 6 or not is_instance_valid(sweep):
			break
	assert_eq(Game.player_health, 5, "BriarSweep hits hero hurtbox even when feet are outside the strip")
	scene.queue_free()
	await Helpers.wait_frames(tree, 2)


func test_hammer_loads_per_direction_boxes_and_is_active_on_impact_only() -> void:
	for dir in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
		var f0 := HeroV2.hammer_box(dir, 0)
		var f1 := HeroV2.hammer_box(dir, 1)
		var f2 := HeroV2.hammer_box(dir, 2)
		assert_false(bool(f0.active), "hammer %s frame 0 startup off" % dir)
		assert_true(bool(f1.active), "hammer %s frame 1 impact on" % dir)
		assert_false(bool(f2.active), "hammer %s frame 2 recovery off" % dir)
	var r := HeroV2.hammer_box(Vector2.RIGHT, 1)
	var l := HeroV2.hammer_box(Vector2.LEFT, 1)
	assert_eq((l.offset as Vector2).x, -(r.offset as Vector2).x, "hammer left mirrors right")
	assert_true((r.offset as Vector2).x - (r.size as Vector2).x * 0.5 >= 0.0, "hammer right does not extend behind hero")
	# Scripted hammer swing hits a beetle in front.
	var scene := await _hub()
	var p := scene.get_node("Player") as Player
	var beetle := scene.get_node("BeetleA") as Node2D
	scene.get_node("BeetleB").queue_free()
	beetle.set("contact_damage", 0)
	beetle.global_position = Vector2(800, 560)
	p.global_position = Vector2(800, 490)
	p.facing = Vector2.DOWN
	p.facing_4 = Vector2.DOWN
	p.item_slot = load("res://items/hammer.tres") as ItemData
	await Helpers.wait_frames(tree, 2)
	var hp0: int = beetle.get("health")
	p.use_item()
	for i in 30:
		await tree.physics_frame
		if p.state != Player.State.ATTACK and i > 2:
			break
	assert_true((not is_instance_valid(beetle)) or int(beetle.get("health")) < hp0, "hammer swing hits beetle in front")


func test_boss_hurtboxes_cover_upper_body() -> void:
	for entry in [
		["res://boughmother.tscn", -200.0],
		["res://stormcrown_roc.tscn", -200.0],
		["res://briarheart.tscn", -120.0],
	]:
		Helpers.reset_run()
		var boss := (load(entry[0]) as PackedScene).instantiate() as Node2D
		boss.set_physics_process(false)
		tree.root.add_child(boss)
		await Helpers.wait_frames(tree, 2)
		var hurt := _rect(boss.get_node("Hurtbox/CollisionShape2D"))
		assert_true(hurt.position.y <= float(entry[1]), "%s hurtbox top %.1f reaches <= %.1f" % [entry[0], hurt.position.y, float(entry[1])])
		Helpers.free_node(boss)
		await Helpers.wait_frames(tree, 1)


func test_pickup_drop_is_on_pickup_layer_not_enemy_hurtbox() -> void:
	assert_eq(ProjectSettings.get_setting("layer_names/2d_physics/layer_7"), "pickup")
	var drop := (load("res://pickup_drop.tscn") as PackedScene).instantiate() as Area2D
	tree.root.add_child(drop)
	await Helpers.wait_frames(tree, 1)
	assert_eq(drop.collision_layer, 64, "drop is on layer 7 (pickup)")
	assert_eq(drop.collision_mask, 2, "drop scans hero body")
	Helpers.free_node(drop)


func _slash_hits_beetle_at_gap(dir: Vector2, gap: float) -> bool:
	var scene := await _hub()
	var p := scene.get_node("Player") as Player
	var beetle := scene.get_node("BeetleA") as Node2D
	scene.get_node("BeetleB").queue_free()
	beetle.set("contact_damage", 0)
	beetle.global_position = Vector2(800, 560)
	await Helpers.wait_frames(tree, 2)
	var eb := _rect(beetle.get_node("CollisionShape2D"))
	var pb := _rect(p.get_node("CollisionShape2D"))
	if dir == Vector2.DOWN:
		p.global_position = Vector2(beetle.global_position.x, eb.position.y - gap)
	elif dir == Vector2.UP:
		p.global_position = Vector2(beetle.global_position.x, eb.end.y + gap + pb.size.y)
	elif dir == Vector2.RIGHT:
		p.global_position = Vector2(eb.position.x - gap - pb.size.x * 0.5, beetle.global_position.y + 24.0)
	else:
		p.global_position = Vector2(eb.end.x + gap + pb.size.x * 0.5, beetle.global_position.y + 24.0)
	p.facing = dir
	p.facing_4 = dir
	await Helpers.wait_frames(tree, 2)
	var hp0: int = beetle.get("health")
	p.attack()
	for i in 30:
		await tree.physics_frame
		if p.state != Player.State.ATTACK and i > 2:
			break
	var hit: bool = (not is_instance_valid(beetle)) or int(beetle.get("health")) < hp0
	scene.queue_free()
	await Helpers.wait_frames(tree, 2)
	return hit


func test_side_sword_reach_matches_up_and_down() -> void:
	var r := HeroV2.sword_box(Vector2.RIGHT, 0)
	assert_eq(r.size, Vector2(132, 108))
	assert_eq(r.offset, Vector2(78, -48))
	assert_true((r.offset as Vector2).x - (r.size as Vector2).x * 0.5 >= 0.0, "right sword does not extend behind hero")
	for dir in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
		assert_true(await _slash_hits_beetle_at_gap(dir, 118.0), "slash %s hits at 118 px gap" % dir)
		assert_false(await _slash_hits_beetle_at_gap(dir, 124.0), "slash %s misses at 124 px gap" % dir)
