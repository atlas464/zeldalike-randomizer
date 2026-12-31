class_name VineWhip
extends RefCounted
## Vine Whip use: swing from a branch, pull a pullable, or lash.
## Targets are found by group and data flags, never by item name.

const REACH := 168.0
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


static func _pose(player: Player) -> void:
	var anim := StringName("use_vine_whip_%s" % _dir_name(player.facing_4))
	var sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim):
		sprite.play(anim)


static func _lash(player: Player, item: ItemData) -> void:
	Game.play_sfx(USE_SFX)
	var reach := item.whip_range
	var origin := player.global_position
	var facing := player.facing_4
	var tree := player.get_tree()
	if tree == null:
		return
	for node in tree.get_nodes_in_group("enemies"):
		var enemy := node as Node2D
		if enemy == null or not enemy.has_method("take_damage"):
			continue
		var offset := enemy.global_position - origin
		if offset.length() > reach or offset.length() < 6.0:
			continue
		if offset.normalized().dot(facing) < 0.35:
			continue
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
