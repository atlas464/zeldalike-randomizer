class_name Arrow
extends Area2D
## A straight shot from a ranged item. Damage and art come from that item's table row.

var _direction: Vector2 = Vector2.RIGHT
var _speed: float = 960.0
var _damage: int = 1
var _source: ItemData
var _life: float = 0.75
var _spent: bool = false


func launch(direction: Vector2, item: ItemData) -> void:
	_direction = direction if direction != Vector2.ZERO else Vector2.DOWN
	rotation = _direction.angle()
	if item == null:
		return
	_speed = item.projectile_speed
	_damage = item.ranged_damage
	_source = item
	if item.projectile_texture != null:
		$Sprite2D.texture = item.projectile_texture


func _physics_process(delta: float) -> void:
	position += _direction * _speed * delta
	_life -= delta
	if _life <= 0.0 or position.x < 72.0 or position.x > 1848.0 or position.y < 72.0 or position.y > 1008.0:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if _spent:
		return
	var target: Node = area.owner if area.owner != null else area.get_parent()
	if target == null or not target.has_method("take_damage"):
		return
	_spent = true
	target.take_damage(_damage, _direction, _source)
	queue_free()
