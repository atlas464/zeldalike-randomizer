class_name BriarSweep
extends Node2D
## A telegraphed root sweep. It draws a line, then hurts the hero standing on it.

var direction: Vector2 = Vector2.DOWN
var warn_time: float = 0.7
var active_time: float = 0.28
var reach: float = 112.0
var thickness: float = 16.0

var _time: float = 0.0
var _hit: bool = false


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _time >= warn_time and _time < warn_time + active_time:
		_strike()
	elif _time >= warn_time + active_time:
		queue_free()


func _strike() -> void:
	if _hit:
		return
	var room := get_parent()
	if room == null:
		return
	var player := room.get_node_or_null("Player") as Player
	if player == null or player.is_invulnerable():
		return
	var local := to_local(player.global_position)
	if Rect2(0.0, -thickness * 0.5, reach, thickness).has_point(local):
		_hit = true
		player.take_damage(1, global_position)


func _draw() -> void:
	var warning := _time < warn_time
	var pulse := 0.35 + 0.25 * absf(sin(_time * 16.0))
	var color := Color(0.45, 0.28, 0.1, pulse) if warning else Color(0.72, 0.32, 0.12, 0.9)
	draw_rect(Rect2(0.0, -thickness * 0.5, reach, thickness), color)
