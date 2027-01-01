extends "res://tests/assertions.gd"
## General hitbox pass batch 2: all 8 enemy/boss attacks use real EnemyAttackBox
## shapes on layer 6 (player_hurtbox) and never reach past their shape.

const Helpers := preload("res://tests/helpers.gd")


func _setup_arena() -> Dictionary:
	Helpers.reset_run()
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_entrance.tscn")
	var player := scene.get_node("Player") as Player
	Game.player_health = 6
	return {"scene": scene, "player": player}


func _spawn(scene: Node, path: String, pos: Vector2) -> Node2D:
	var n := (load(path) as PackedScene).instantiate() as Node2D
	n.global_position = pos
	n.set("contact_damage", 0)
	scene.add_child(n)
	return n


func test_every_attacking_enemy_has_an_attack_hitbox_on_player_hurtbox_layer() -> void:
	var paths := [
		"res://barkguard.tscn",
		"res://canopy_snapper.tscn",
		"res://gustwing.tscn",
		"res://rootbound_husk.tscn",
		"res://lashvine.tscn",
		"res://vane_sentinel.tscn",
		"res://boughmother.tscn",
		"res://stormcrown_roc.tscn",
	]
	for path in paths:
		Helpers.reset_run()
		var e := (load(path) as PackedScene).instantiate() as Node2D
		e.set_physics_process(false)
		tree.root.add_child(e)
		await Helpers.wait_frames(tree, 2)
		var atk := e.get_node_or_null("AttackHitbox") as EnemyAttackBox
		assert_not_null(atk, "%s has EnemyAttackBox" % path)
		if atk != null:
			assert_eq(atk.collision_mask, PlayerHurtbox.LAYER, "%s AttackHitbox tests player_hurtbox" % path)
			assert_false(atk.is_active(), "%s AttackHitbox starts inactive" % path)
		Helpers.free_node(e)
		await Helpers.wait_frames(tree, 1)


func test_no_enemy_attack_reaches_past_its_shape() -> void:
	var ctx := await _setup_arena()
	var scene: Node = ctx.scene
	var p: Player = ctx.player
	var center := Vector2(960, 540)
	# Test circle shape (RootboundHusk slam r156) and directional rect (Lashvine 336x60, Boughmother wave 336x120, Roc gale 360x144)
	# 1. RootboundHusk slam r156: hurtbox half-width 27 -> hits at dx 175 (closest 148 <= 156), misses at dx 195 (closest 168 > 156)
	var husk := _spawn(scene, "res://rootbound_husk.tscn", center)
	husk.set_physics_process(false)
	await Helpers.wait_frames(tree, 2)
	var hatk := husk.get_node("AttackHitbox") as EnemyAttackBox
	hatk.set_circle(RootboundHusk.SLAM_RADIUS)
	hatk.set_active(true)
	p.global_position = center + Vector2(175, 36)
	assert_true(hatk.hits_player(p), "husk slam hits inside r156")
	p.global_position = center + Vector2(195, 36)
	assert_false(hatk.hits_player(p), "husk slam does not reach past r156")
	hatk.set_active(false)
	husk.queue_free()

	# 2. Lashvine lash 336x60 pointing right: spans x 0..336, y -30..30
	var vine := _spawn(scene, "res://lashvine.tscn", center)
	vine.set_physics_process(false)
	await Helpers.wait_frames(tree, 2)
	var vatk := vine.get_node("AttackHitbox") as EnemyAttackBox
	vatk.set_rect(Vector2(Lashvine.RANGE, Lashvine.LASH_THICKNESS), Vector2(Lashvine.RANGE * 0.5, 0.0), 0.0)
	vatk.set_active(true)
	p.global_position = center + Vector2(350, 36)  # hurtbox left = 323 <= 336
	assert_true(vatk.hits_player(p), "lashvine hits inside 336x60 lane")
	p.global_position = center + Vector2(375, 36)  # hurtbox left = 348 > 336
	assert_false(vatk.hits_player(p), "lashvine does not reach past 336")
	p.global_position = center + Vector2(200, 120)  # hurtbox top = 48 > 30 (sideways outside lane)
	assert_false(vatk.hits_player(p), "lashvine does not hit sideways outside 60 px lane")
	p.global_position = center + Vector2(-80, 36)  # behind lashvine
	assert_false(vatk.hits_player(p), "lashvine does not hit behind")
	vatk.set_active(false)
	vine.queue_free()

	# 3. Barkguard bash 96x108 @(48,0) facing right: spans x 0..96
	var bark := _spawn(scene, "res://barkguard.tscn", center)
	bark.set_physics_process(false)
	await Helpers.wait_frames(tree, 2)
	var batk := bark.get_node("AttackHitbox") as EnemyAttackBox
	batk.set_rect(Barkguard.BASH_BOX_SIZE, Barkguard.BASH_BOX_OFFSET, 0.0)
	batk.set_active(true)
	p.global_position = center + Vector2(110, 36)  # hurtbox left = 83 <= 96
	assert_true(batk.hits_player(p), "barkguard bash hits in front")
	p.global_position = center + Vector2(140, 36)  # hurtbox left = 113 > 96
	assert_false(batk.hits_player(p), "barkguard bash does not reach past 96")
	p.global_position = center + Vector2(-60, 36)  # behind
	assert_false(batk.hits_player(p), "barkguard bash does not hit behind")
	batk.set_active(false)
	bark.queue_free()

	# 4. Boughmother phase 2 wave 336x120 (old was 540 circle!)
	var bough := _spawn(scene, "res://boughmother.tscn", center)
	bough.set_physics_process(false)
	await Helpers.wait_frames(tree, 2)
	bough.set("health", 10)  # phase 2
	p.global_position = center + Vector2(450, 36)  # inside old 540 circle, outside new 336 wave
	Game.player_health = 6
	bough.call("_attack")
	assert_eq(Game.player_health, 6, "Boughmother phase 2 wave does not hit at 450 px (old 540 circle)")
	p.global_position = center + Vector2(300, 36)  # inside 336x120 wave
	bough.call("_attack")
	assert_eq(Game.player_health, 5, "Boughmother phase 2 wave hits inside 336x120")
	bough.queue_free()

	# 5. Stormcrown Roc airborne gale 360x144 (old was 480 circle!)
	var roc := _spawn(scene, "res://stormcrown_roc.tscn", center)
	roc.set_physics_process(false)
	await Helpers.wait_frames(tree, 2)
	p._invulnerable_left = 0.0
	p.global_position = center + Vector2(440, 36)  # inside old 480 circle, outside new 360 gale
	Game.player_health = 6
	roc.call("_attack")
	assert_eq(Game.player_health, 6, "Stormcrown Roc airborne gale does not hit at 440 px (old 480 circle)")
	p.global_position = center + Vector2(320, 36)  # inside 360x144 gale
	roc.call("_attack")
	assert_eq(Game.player_health, 5, "Stormcrown Roc airborne gale hits inside 360x144")
	roc.queue_free()

	scene.queue_free()
	await Helpers.wait_frames(tree, 2)


func test_scripted_live_attacks_deal_1_damage_when_hero_stands_in_shape() -> void:
	# Verify live physics state machines for VaneSentinel clap, CanopySnapper sweep, Gustwing dive
	var ctx := await _setup_arena()
	var scene: Node = ctx.scene
	var p: Player = ctx.player
	var center := Vector2(960, 540)

	var sent := _spawn(scene, "res://vane_sentinel.tscn", center)
	await Helpers.wait_frames(tree, 2)
	p.global_position = center + Vector2(260, 36)
	sent.set("_facing", Vector2.RIGHT)
	sent.set("_phase", VaneSentinel.Phase.CLAP)
	sent.set("_time", 0.2)
	sent.set("_hit", false)
	Game.player_health = 6
	await tree.physics_frame
	await tree.physics_frame
	assert_eq(Game.player_health, 5, "VaneSentinel live clap deals 1 inside 360x96")
	sent.queue_free()

	p._invulnerable_left = 0.0
	Game.player_health = 6
	var snap := _spawn(scene, "res://canopy_snapper.tscn", center)
	await Helpers.wait_frames(tree, 2)
	p.global_position = center + Vector2(140, 36)
	snap.set("_phase", CanopySnapper.Phase.SWEEP)
	snap.set("_time", 0.2)
	snap.set("_hit", false)
	await tree.physics_frame
	await tree.physics_frame
	assert_eq(Game.player_health, 5, "CanopySnapper live sweep deals 1 inside r156")
	snap.queue_free()

	p._invulnerable_left = 0.0
	Game.player_health = 6
	var bird := _spawn(scene, "res://gustwing.tscn", center)
	await Helpers.wait_frames(tree, 2)
	p.global_position = center + Vector2(70, 36)
	bird.set("_phase", Gustwing.Phase.DIVE)
	bird.set("_time", 0.2)
	bird.set("_hit", false)
	await tree.physics_frame
	await tree.physics_frame
	assert_eq(Game.player_health, 5, "Gustwing live dive deals 1 inside 132x84")
	bird.queue_free()

	scene.queue_free()
	await Helpers.wait_frames(tree, 2)
