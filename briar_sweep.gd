class_name BriarSweep
extends Node2D
## A telegraphed root sweep. It draws a line, then hurts the hero hurtbox
## overlapping its active rectangle.

var direction: Vector2 = Vector2.DOWN
var warn_time: float = 0.7
var active_time: float = 0.28
var reach: float = 672.0
var thickness: float = 96.0

var _time: float = 0.0
var _hit: bool = false
var _hitbox: Area2D
var _shape: CollisionShape2D


func _ready() -> void:
	_hitbox = Area2D.new()
	_hitbox.name = "AttackHitbox"
	_hitbox.collision_layer = 0
	_hitbox.collision_mask = PlayerHurtbox.LAYER
	_hitbox.monitoring = false
	_hitbox.monitorable = false
	_shape = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(reach, thickness)
	_shape.shape = rect
	_shape.position = Vector2(reach * 0.5, 0.0)
	_shape.disabled = true
	_hitbox.add_child(_shape)
	add_child(_hitbox)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	var active := _time >= warn_time and _time < warn_time + active_time
	if _hitbox != null:
		_hitbox.monitoring = active
		_shape.disabled = not active
	if active:
		_strike()
	elif _time >= warn_time + active_time:
		if not _hit:
			_strike()
		queue_free()


func _strike() -> void:
	if _hit:
		return
	if _hitbox != null and _hitbox.monitoring:
		for area in _hitbox.get_overlapping_areas():
			var p := PlayerHurtbox.player_of(area)
			if p != null and not p.is_invulnerable():
				_hit = true
				p.take_damage(1, global_position)
				return
	# Also test hurtbox corners in local space on the first active frame before
	# the physics server refreshes overlaps.
	var room := get_parent()
	if room == null:
		return
	var player := room.get_node_or_null("Player") as Player
	if player == null or player.is_invulnerable():
		return
	if _overlaps_hurtbox(player):
		_hit = true
		player.take_damage(1, global_position)


func _overlaps_hurtbox(player: Player) -> bool:
	var hurt_shape := player.get_node_or_null("Hurtbox/CollisionShape2D") as CollisionShape2D
	if hurt_shape == null or not (hurt_shape.shape is RectangleShape2D):
		return false
	var h := (hurt_shape.shape as RectangleShape2D).size * 0.5
	var sweep := Rect2(0.0, -thickness * 0.5, reach, thickness)
	var pts := [
		to_local(hurt_shape.global_position + Vector2(-h.x, -h.y)),
		to_local(hurt_shape.global_position + Vector2(h.x, -h.y)),
		to_local(hurt_shape.global_position + Vector2(h.x, h.y)),
		to_local(hurt_shape.global_position + Vector2(-h.x, h.y)),
	]
	var aabb := Rect2(pts[0], Vector2.ZERO)
	for pt in pts:
		if sweep.has_point(pt):
			return true
		aabb = aabb.expand(pt)
	return sweep.intersects(aabb)


func _draw() -> void:
	var warning := _time < warn_time
	var pulse := 0.35 + 0.25 * absf(sin(_time * 16.0))
	var color := Color(0.45, 0.28, 0.1, pulse) if warning else Color(0.72, 0.32, 0.12, 0.9)
	draw_rect(Rect2(0.0, -thickness * 0.5, reach, thickness), color)
