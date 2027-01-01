class_name GaleleafFan
extends RefCounted
## Galeleaf Fan use: a gust in the facing direction. It pushes enemies and
## light objects, spins or clears fan targets, and deflects light projectiles.
## Tests a directed gust rectangle against target hurtboxes/bodies (G17).

const USE_SFX := preload("res://assets/audio/sfx/sfx_use_item.ogg")
const PUSH := 168.0
const MIN_ALONG := 24.0


static func use(player: Player, item: ItemData) -> void:
	if player == null or item == null:
		return
	var tree := player.get_tree()
	if tree == null:
		return
	_pose(player)
	Game.play_sfx(item.use_sound if item.use_sound != null else USE_SFX)
	var dir := player.facing_4
	if dir == Vector2.ZERO:
		dir = Vector2.DOWN
	var origin := player.global_position
	var reach := item.gust_range
	var half := item.gust_half_width
	_hit_group(tree, "fan_targets", origin, dir, reach, half, item)
	_hit_group(tree, "light_blocks", origin, dir, reach, half, item)
	_hit_group(tree, "gust_blocks", origin, dir, reach, half, item)
	_push_enemies(tree, origin, dir, reach, half)
	_deflect_shots(tree, origin, dir, reach, half)
	_spawn_streak(player, dir, reach)


static func in_gust(origin: Vector2, dir: Vector2, point: Vector2, reach: float, half: float) -> bool:
	var offset := point - origin
	var along := offset.dot(dir)
	if along < MIN_ALONG or along > reach:
		return false
	var side := offset - dir * along
	return side.length() <= half


## World-space gust rectangle starting MIN_ALONG in front of origin and extending to reach.
static func gust_rect(origin: Vector2, dir: Vector2, reach: float, half: float) -> Rect2:
	var d := dir.normalized() if dir.length() > 0.01 else Vector2.DOWN
	var length := maxf(reach - MIN_ALONG, 1.0)
	var center := origin + d * (MIN_ALONG + length * 0.5)
	if absf(d.x) >= absf(d.y):
		return Rect2(center - Vector2(length * 0.5, half), Vector2(length, half * 2.0))
	return Rect2(center - Vector2(half, length * 0.5), Vector2(half * 2.0, length))


static func node_in_gust(origin: Vector2, dir: Vector2, node: Node2D, reach: float, half: float) -> bool:
	var box := gust_rect(origin, dir, reach, half)
	var shape_node := node.get_node_or_null("Hurtbox/CollisionShape2D") as CollisionShape2D
	if shape_node == null:
		shape_node = node.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node != null and shape_node.shape is RectangleShape2D:
		var sz := (shape_node.shape as RectangleShape2D).size
		var target := Rect2(shape_node.global_position - sz * 0.5, sz)
		return box.intersects(target)
	if shape_node != null and shape_node.shape is CircleShape2D:
		var r := (shape_node.shape as CircleShape2D).radius
		var target := Rect2(shape_node.global_position - Vector2(r, r), Vector2(r * 2.0, r * 2.0))
		return box.intersects(target)
	return in_gust(origin, dir, node.global_position, reach, half)


static func _hit_group(tree: SceneTree, group: String, origin: Vector2, dir: Vector2, reach: float, half: float, item: ItemData) -> void:
	for node in tree.get_nodes_in_group(group):
		if node == null or not is_instance_valid(node):
			continue
		var body := node as Node2D
		if body == null:
			continue
		if not node_in_gust(origin, dir, body, reach, half):
			continue
		if node.has_method("receive_gust"):
			node.receive_gust(dir, item)


static func _push_enemies(tree: SceneTree, origin: Vector2, dir: Vector2, reach: float, half: float) -> void:
	for node in tree.get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if enemy == null or enemy.is_dead:
			continue
		if not node_in_gust(origin, dir, enemy, reach, half):
			continue
		if enemy.has_method("receive_gust"):
			enemy.receive_gust(dir, null)
		else:
			enemy.velocity = dir * 840.0
			enemy.global_position += dir * PUSH


static func _deflect_shots(tree: SceneTree, origin: Vector2, dir: Vector2, reach: float, half: float) -> void:
	for node in tree.get_nodes_in_group("light_projectiles"):
		if node == null or not is_instance_valid(node):
			continue
		var shot := node as Node2D
		if shot == null:
			continue
		if not node_in_gust(origin, dir, shot, reach, half):
			continue
		if node.has_method("deflect"):
			node.deflect(dir)
		else:
			shot.queue_free()


static func _pose(player: Player) -> void:
	var anim := StringName("use_galeleaf_fan_%s" % _dir_name(player.facing_4))
	var sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim):
		sprite.play(anim)


static func _dir_name(facing: Vector2) -> String:
	if absf(facing.x) > absf(facing.y):
		return "right" if facing.x > 0.0 else "left"
	return "down" if facing.y > 0.0 else "up"


static func _spawn_streak(player: Player, dir: Vector2, reach: float) -> void:
	var host := player.get_tree().current_scene
	if host == null:
		return
	var streak := Polygon2D.new()
	streak.color = Color(0.81, 0.90, 0.96, 0.85)
	var side := Vector2(-dir.y, dir.x) * 36.0
	var start := player.global_position + dir * 60.0
	var tip := player.global_position + dir * reach
	streak.polygon = PackedVector2Array([start + side, tip, start - side])
	streak.z_index = 8
	host.add_child(streak)
	var tween := streak.create_tween()
	tween.tween_property(streak, "modulate:a", 0.0, 0.18)
	tween.tween_callback(streak.queue_free)
