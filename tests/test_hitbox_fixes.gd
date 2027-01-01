extends "res://tests/assertions.gd"
## Hitbox fixes 1-4 (docs/HITBOXES.md): hero body on the feet, hero hurtbox on
## layer 6, per-frame sword boxes from data/hitboxes.json, 267 ms slash.

const Helpers := preload("res://tests/helpers.gd")
const DATA_PATH := "res://data/hitboxes.json"
const FRAMES_PATH := "res://art/hero_v2/hero_v2_frames.json"
const HUB := "res://rooms/d1_central_hub.tscn"


func _json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed as Dictionary if typeof(parsed) == TYPE_DICTIONARY else {}


func _ints(values: Array) -> Array:
	var out: Array = []
	for v in values:
		out.append(int(v))
	return out


func _rect(shape_node: CollisionShape2D) -> Rect2:
	var r := shape_node.shape as RectangleShape2D
	return Rect2(shape_node.global_position - r.size * 0.5, r.size)


func _hub() -> Node:
	Helpers.reset_run()
	var scene: Node = await Helpers.load_scene(tree, HUB)
	for e in tree.get_nodes_in_group("enemies"):
		e.set_physics_process(false)
	return scene


func test_hero_body_sits_on_the_feet() -> void:
	var scene := await _hub()
	var p := scene.get_node("Player") as Player
	var body := _rect(p.get_node("CollisionShape2D"))
	assert_eq(body.size, Vector2(60, 36))
	assert_true(is_equal_approx(body.end.y, p.global_position.y), "body bottom edge is on the feet")
	assert_true(is_equal_approx(body.get_center().x, p.global_position.x), "body is centred on the feet")


func test_hero_hurtbox_is_on_the_player_hurtbox_layer() -> void:
	var scene := await _hub()
	var p := scene.get_node("Player") as Player
	var hurt := p.get_node_or_null("Hurtbox") as Area2D
	assert_not_null(hurt, "hero has a Hurtbox area")
	if hurt == null:
		return
	assert_eq(hurt.collision_layer, 32, "hurtbox is on layer 6 (player_hurtbox)")
	assert_eq(ProjectSettings.get_setting("layer_names/2d_physics/layer_6"), "player_hurtbox")
	var r := _rect(hurt.get_node("CollisionShape2D"))
	assert_eq(r.size, Vector2(54, 72))
	assert_true(is_equal_approx(r.end.y, p.global_position.y), "hurtbox bottom edge is on the feet")
	assert_eq(p.collision_layer, 2, "body stays on the player layer")


func test_enemy_contact_areas_test_the_hurtbox_layer() -> void:
	var scene := await _hub()
	var checked := 0
	for e in tree.get_nodes_in_group("enemies"):
		var contact := e.get_node_or_null("ContactDamage") as Area2D
		if contact == null:
			continue
		checked += 1
		assert_eq(contact.collision_mask, 32, "%s contact scans the player hurtbox" % e.name)
	assert_true(checked > 0, "hub has enemies with contact areas")


func test_walking_into_an_enemy_deals_contact_damage_through_the_hurtbox() -> void:
	var scene := await _hub()
	var p := scene.get_node("Player") as Player
	var beetle := scene.get_node("BeetleA") as Node2D
	scene.get_node("BeetleB").queue_free()
	Game.player_health = 6
	p.global_position = beetle.global_position + Vector2(0, 200)
	await Helpers.wait_frames(tree, 2)
	Input.action_press("move_up")
	for i in 90:
		await tree.physics_frame
		if Game.player_health < 6:
			break
	Input.action_release("move_up")
	assert_eq(Game.player_health, 5, "touching the beetle costs 1")


func _slash_hits_beetle_at_gap(dir: Vector2, gap: float) -> bool:
	var scene := await _hub()
	var p := scene.get_node("Player") as Player
	var beetle := scene.get_node("BeetleA") as Node2D
	var other := scene.get_node("BeetleB")
	other.queue_free()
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


func test_down_slash_hits_at_a_96_px_gap_and_misses_beyond_about_120() -> void:
	assert_true(await _slash_hits_beetle_at_gap(Vector2.DOWN, 96.0), "down slash hits a beetle one tile away")
	assert_false(await _slash_hits_beetle_at_gap(Vector2.DOWN, 124.0), "down slash misses at a 124 px gap")


func test_slash_hits_in_every_direction_up_close() -> void:
	for dir in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
		assert_true(await _slash_hits_beetle_at_gap(dir, 40.0), "slash %s hits at a 40 px gap" % dir)


func test_sword_box_is_active_on_frames_1_to_4_only() -> void:
	for frame in 6:
		var box: Dictionary = HeroV2.sword_box(Vector2.DOWN, frame)
		assert_eq(bool(box.active), frame <= 3, "down frame %d active state" % (frame + 1))
	var down: Dictionary = HeroV2.sword_box(Vector2.DOWN, 0)
	assert_eq(down.size, Vector2(168, 132))
	assert_eq(down.offset, Vector2(0, 30))
	var left: Dictionary = HeroV2.sword_box(Vector2.LEFT, 0)
	var right: Dictionary = HeroV2.sword_box(Vector2.RIGHT, 0)
	assert_eq((left.offset as Vector2).x, -(right.offset as Vector2).x, "left mirrors right")


func test_slash_lasts_267_ms() -> void:
	assert_true(absf(HeroV2.slash_duration_seconds() - 0.267) < 0.0005, "slash duration is 267 ms")
	var frames: Dictionary = _json(FRAMES_PATH)
	for dir in ["down", "right", "up"]:
		var timing: Array = []
		for f in frames["animations"]["slash_%s" % dir]["frames"]:
			timing.append(int(f["duration_ms"]))
		assert_eq(timing, [33, 33, 34, 67, 50, 50], "slash_%s timings" % dir)
	var baked := load("res://art/hero_v2/hero_v2_frames.tres") as SpriteFrames
	for dir in ["down", "left", "right", "up"]:
		var total := 0.0
		for i in baked.get_frame_count("attack_%s" % dir):
			total += baked.get_frame_duration("attack_%s" % dir, i)
		assert_true(absf(total - 267.0) < 0.01, "baked attack_%s lasts 267 ms" % dir)


func test_hitbox_data_keeps_previous_values_and_matches_implemented() -> void:
	var hero: Dictionary = _json(DATA_PATH)["owners"]["hero"]
	assert_eq(_ints(hero["previous"]["body"]["size"]), [84, 48])
	assert_eq(_ints(hero["previous"]["body"]["offset"]), [0, 24])
	assert_eq(_ints(hero["previous"]["slash_timing_ms"]), [50, 50, 50, 100, 83, 67])
	assert_eq(_ints(hero["implemented"]["body"]["size"]), [60, 36])
	assert_eq(_ints(hero["implemented"]["hurtbox"]["size"]), [54, 72])
	var down: Dictionary = hero["animations"]["slash_down"]["implemented"]["frames"][0]["attack"]
	assert_eq(_ints(down["size"]), [168, 132])
	assert_eq(_ints(down["offset"]), [0, 30])
