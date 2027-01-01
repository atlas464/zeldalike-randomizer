class_name EnemyAttackBox
extends Area2D
## Shared attack hitbox for enemies and bosses. Always tests layer 6
## (player_hurtbox), stays disabled outside active attack frames, and draws
## in the F4 hitbox viewer.

var _shape_node: CollisionShape2D


func _init() -> void:
	name = "AttackHitbox"
	collision_layer = 0
	collision_mask = PlayerHurtbox.LAYER
	monitoring = false
	monitorable = false
	_shape_node = CollisionShape2D.new()
	_shape_node.disabled = true
	add_child(_shape_node)


func set_rect(size: Vector2, local_offset: Vector2 = Vector2.ZERO, angle: float = 0.0) -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	_shape_node.shape = rect
	position = Vector2.ZERO
	rotation = angle
	_shape_node.position = local_offset
	_shape_node.rotation = 0.0


func set_circle(radius: float, local_offset: Vector2 = Vector2.ZERO) -> void:
	var circle := CircleShape2D.new()
	circle.radius = radius
	_shape_node.shape = circle
	position = Vector2.ZERO
	rotation = 0.0
	_shape_node.position = local_offset
	_shape_node.rotation = 0.0


func set_active(active: bool) -> void:
	monitoring = active
	_shape_node.disabled = not active


func is_active() -> bool:
	return monitoring and not _shape_node.disabled


## Exact test against the player's hurtbox. Never reaches past the shape.
func hits_player(player: Player) -> bool:
	if not is_active() or player == null or player.is_invulnerable():
		return false
	var hurt_shape := player.get_node_or_null("Hurtbox/CollisionShape2D") as CollisionShape2D
	if hurt_shape == null or not (hurt_shape.shape is RectangleShape2D):
		return false
	var h := (hurt_shape.shape as RectangleShape2D).size * 0.5
	var hurt_rect := Rect2(hurt_shape.global_position - h, h * 2.0)
	if _shape_node.shape is CircleShape2D:
		var r := (_shape_node.shape as CircleShape2D).radius
		var c := _shape_node.global_position
		var closest := Vector2(
			clampf(c.x, hurt_rect.position.x, hurt_rect.end.x),
			clampf(c.y, hurt_rect.position.y, hurt_rect.end.y)
		)
		return c.distance_squared_to(closest) <= r * r
	if _shape_node.shape is RectangleShape2D:
		var ah := (_shape_node.shape as RectangleShape2D).size * 0.5
		var xf := _shape_node.global_transform
		var poly_a := [
			xf * Vector2(-ah.x, -ah.y),
			xf * Vector2(ah.x, -ah.y),
			xf * Vector2(ah.x, ah.y),
			xf * Vector2(-ah.x, ah.y),
		]
		var poly_b := [
			hurt_rect.position,
			Vector2(hurt_rect.end.x, hurt_rect.position.y),
			hurt_rect.end,
			Vector2(hurt_rect.position.x, hurt_rect.end.y),
		]
		return _sat_overlap(poly_a, poly_b)
	return false


static func _sat_overlap(a: Array, b: Array) -> bool:
	for poly in [a, b]:
		for i in 2:
			var edge: Vector2 = (poly[(i + 1) % 4] as Vector2) - (poly[i] as Vector2)
			var axis := Vector2(-edge.y, edge.x).normalized()
			var min_a := INF
			var max_a := -INF
			for p in a:
				var d := (p as Vector2).dot(axis)
				min_a = minf(min_a, d)
				max_a = maxf(max_a, d)
			var min_b := INF
			var max_b := -INF
			for p in b:
				var d := (p as Vector2).dot(axis)
				min_b = minf(min_b, d)
				max_b = maxf(max_b, d)
			if max_a < min_b or max_b < min_a:
				return false
	return true
