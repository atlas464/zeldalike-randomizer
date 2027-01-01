class_name VineWhip
extends RefCounted
## Vine Whip use: swing from a branch, pull a pullable, or lash.
## Targets are found by group and data flags, never by item name.
## Lash uses a directed rectangle tested against enemy hurtboxes (G16).

const REACH := 168.0
const LASH_HALF_WIDTH := 48.0
const USE_SFX := preload("res://assets/audio/sfx/sfx_use_item.ogg")


static func use(player: Player, item: ItemData) -> void:
	if player == null or item == null:
		return
	var tree := player.get_tree()
	if tree == null:
		return
	var swing := _nearest(tree, "swing_anchors", player, REACH)
	if swing != null and swing.has_method("try_swing"):
		if swing.try_swing(player):
			_pose(player)
			return
	var pull := _nearest(tree, "whip_pullables", player, item.whip_range)
	if pull != null and pull.has_method("try_pull"):
		if pull.try_pull(player):
			_pose(player)
			Game.play_sfx(USE_SFX)
			return
	_lash(player, item)
	_pose(player)


## World-space lash rectangle starting at the hero and extending reach px along facing.
static func lash_rect(origin: Vector2, facing: Vector2, reach: float, half_width: float = LASH_HALF_WIDTH) -> Rect2:
	var dir := facing.normalized() if facing.length() > 0.01 else Vector2.DOWN
	var center := origin + Vector2(0, -36) + dir * (reach * 0.5)
	if absf(dir.x) >= absf(dir.y):
		return Rect2(center - Vector2(reach * 0.5, half_width), Vector2(reach, half_width * 2.0))
	return Rect2(center - Vector2(half_width, reach * 0.5), Vector2(half_width * 2.0, reach))


static func _target_rect(node: Node2D) -> Rect2:
	var shape_node := node.get_node_or_null("Hurtbox/CollisionShape2D") as CollisionShape2D
	if shape_node == null:
		shape_node = node.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node != null and shape_node.shape is RectangleShape2D:
		var sz := (shape_node.shape as RectangleShape2D).size
		return Rect2(shape_node.global_position - sz * 0.5, sz)
	return Rect2(node.global_position - Vector2(12, 12), Vector2(24, 24))


static func _pose(player: Player) -> void:
	var anim := StringName("use_vine_whip_%s" % _dir_name(player.facing_4))
	var sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim):
		sprite.play(anim)


static func _lash(player: Player, item: ItemData) -> void:
	Game.play_sfx(USE_SFX)
	var reach := item.whip_range
	var facing := player.facing_4 if player.facing_4 != Vector2.ZERO else Vector2.DOWN
	var box := lash_rect(player.global_position, facing, reach)
	var tree := player.get_tree()
	if tree == null:
		return
	for node in tree.get_nodes_in_group("enemies"):
		var enemy := node as Node2D
		if enemy == null or not enemy.has_method("take_damage"):
			continue
		if box.intersects(_target_rect(enemy)):
			enemy.take_damage(item.whip_damage, facing, item)


static func _nearest(tree: SceneTree, group: String, player: Player, reach: float) -> Node:
	var best: Node = null
	var best_d := reach
	for node in tree.get_nodes_in_group(group):
		var n := node as Node2D
		if n == null:
			continue
		var d := n.global_position.distance_to(player.global_position)
		if d <= best_d:
			best_d = d
			best = n
	return best


static func _dir_name(dir: Vector2) -> String:
	if dir == Vector2.UP:
		return "up"
	if dir == Vector2.LEFT:
		return "left"
	if dir == Vector2.RIGHT:
		return "right"
	return "down"
