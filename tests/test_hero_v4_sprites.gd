extends "res://tests/assertions.gd"
## Hero v4 sprites: v3 walks in 192x192 cells and v4 slashes in 336x336 cells,
## with both feet anchors on the player origin, and a separately drawn left slash.

const Helpers := preload("res://tests/helpers.gd")
const WALK_SHEET := "res://art/hero_v4/hero_v4_walks_192_sheet.png"
const SLASH_SHEET := "res://art/hero_v4/hero_v4_slashes_336_sheet.png"
const HUB := "res://rooms/d1_central_hub.tscn"


func _atlas(frames: SpriteFrames, anim: String, i: int) -> AtlasTexture:
	return frames.get_frame_texture(anim, i) as AtlasTexture


## Where the cell's feet anchor lands relative to the player origin, given the
## sprite offset player.gd applies for that animation (sprite is centered).
func _feet_on_origin(frames: SpriteFrames, anim: String, i: int, anchor: Vector2) -> Vector2:
	var tex := _atlas(frames, anim, i)
	var size := tex.region.size
	return HeroV2.sprite_offset_for(anim) + anchor - size * 0.5


func test_slash_frames_use_336_cells_with_aligned_feet_anchor() -> void:
	var baked := load(HeroV2.FRAMES_PATH) as SpriteFrames
	assert_not_null(baked, "v4 SpriteFrames load")
	for dir in ["down", "up", "right", "left"]:
		var anim := "attack_%s" % dir
		assert_eq(baked.get_frame_count(anim), 6, "%s has 6 frames" % anim)
		var total := 0.0
		for i in 6:
			var tex := _atlas(baked, anim, i)
			assert_not_null(tex, "%s frame %d is an atlas frame" % [anim, i])
			assert_eq(tex.atlas.resource_path, SLASH_SHEET, "%s frame %d comes from the 336 slash sheet" % [anim, i])
			assert_eq(tex.region.size, Vector2(336, 336), "%s frame %d is a 336x336 cell" % [anim, i])
			assert_eq(_feet_on_origin(baked, anim, i, Vector2(168, 204)), Vector2.ZERO, "%s frame %d feet anchor sits on the player origin" % [anim, i])
			total += baked.get_frame_duration(anim, i)
		assert_true(absf(total - 267.0) < 0.01, "%s lasts 267 ms" % anim)
	for dir in ["down", "up", "right", "left"]:
		for base in ["walk", "idle"]:
			var anim := "%s_%s" % [base, dir]
			for i in baked.get_frame_count(anim):
				var tex := _atlas(baked, anim, i)
				assert_eq(tex.atlas.resource_path, WALK_SHEET, "%s frame %d comes from the 192 walk sheet" % [anim, i])
				assert_eq(tex.region.size, Vector2(192, 192), "%s frame %d is a 192x192 cell" % [anim, i])
				assert_eq(_feet_on_origin(baked, anim, i, Vector2(96, 168)), Vector2.ZERO, "%s frame %d feet anchor sits on the player origin" % [anim, i])


func test_left_slash_is_drawn_separately_and_not_flipped() -> void:
	var baked := load(HeroV2.FRAMES_PATH) as SpriteFrames
	var sheet := (load(SLASH_SHEET) as Texture2D).get_image()
	for i in 6:
		var left := _atlas(baked, "attack_left", i)
		var right := _atlas(baked, "attack_right", i)
		assert_eq(left.region.position.y, 1008.0, "attack_left frame %d is on the slash_left row" % i)
		assert_true(left.region != right.region, "attack_left frame %d is not the right slash cell" % i)
		var l := sheet.get_region(Rect2i(left.region))
		var r := sheet.get_region(Rect2i(right.region))
		r.flip_x()
		var diff := 0
		for y in 336:
			for x in 336:
				if l.get_pixel(x, y) != r.get_pixel(x, y):
					diff += 1
		assert_true(diff > 1000, "attack_left frame %d differs from a flip of attack_right (%d px)" % [i, diff])
	assert_false(HeroV2.sprite_flip_for("attack_left", Vector2.LEFT), "left slash is not flip_h mirrored")
	assert_true(HeroV2.sprite_flip_for("walk_left", Vector2.LEFT), "left walk still mirrors the right walk")
	assert_true(HeroV2.sprite_flip_for("idle_left", Vector2.LEFT), "left idle still mirrors the right idle")
	assert_false(HeroV2.sprite_flip_for("attack_right", Vector2.RIGHT), "right slash is not flipped")


func test_ingame_walk_and_slash_keep_feet_anchor_and_left_slash_unflipped() -> void:
	Helpers.reset_run()
	var scene: Node = await Helpers.load_scene(tree, HUB)
	var p := scene.get_node("Player") as Player
	var sprite := p.get_node("AnimatedSprite2D") as AnimatedSprite2D
	assert_eq(sprite.sprite_frames.resource_path, HeroV2.FRAMES_PATH, "player uses the v4 frames")
	var body := p.get_node("CollisionShape2D") as CollisionShape2D
	var hurt := p.get_node("Hurtbox/CollisionShape2D") as CollisionShape2D
	p.set_physics_process(false)
	var dirs := {"down": Vector2.DOWN, "up": Vector2.UP, "right": Vector2.RIGHT, "left": Vector2.LEFT}
	for name in dirs:
		var d: Vector2 = dirs[name]
		p.facing = d
		p.facing_4 = d
		p.set("_attack_time_left", 0.0)
		p.state = Player.State.WALK
		p.call("_play_animation", "walk")
		await Helpers.wait_frames(tree, 2)
		assert_eq(String(sprite.animation), "walk_%s" % name, "walk_%s plays" % name)
		assert_eq(sprite.offset, Vector2(0, -72), "walk_%s uses the 192 cell offset" % name)
		assert_eq(sprite.flip_h, name == "left", "walk_%s flip_h" % name)
		p.attack()
		await Helpers.wait_frames(tree, 2)
		assert_eq(String(sprite.animation), "attack_%s" % name, "attack_%s plays" % name)
		assert_eq(sprite.offset, Vector2(0, -36), "attack_%s uses the 336 cell offset" % name)
		assert_false(sprite.flip_h, "attack_%s is not flipped" % name)
		assert_eq(body.position, Vector2(0, -18), "body stays on the feet anchor during attack_%s" % name)
		assert_eq(hurt.position, Vector2(0, -36), "hurtbox stays on the feet anchor during attack_%s" % name)
		await Helpers.wait_seconds(tree, 0.35)
	scene.queue_free()
	await Helpers.wait_frames(tree, 2)
