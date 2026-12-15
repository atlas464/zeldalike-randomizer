class_name Boss
extends Enemy
## Boss. Health changes only when the hit comes from vulnerable_to (the hammer entry).
## A sword swing flashes the body and deals no damage.

@export var vulnerable_to: ItemData

var _reject_tween: Tween


func take_damage(amount: int, from_dir: Vector2 = Vector2.ZERO, source: ItemData = null) -> void:
	if not Game.same_item(source, vulnerable_to):
		_reject()
		return
	super.take_damage(amount, from_dir, source)


func _reject() -> void:
	if is_dead:
		return
	if _reject_tween != null:
		_reject_tween.kill()
	_sprite.modulate = Color(0.55, 0.55, 0.7)
	_reject_tween = create_tween()
	_reject_tween.tween_property(_sprite, "modulate", Color.WHITE, 0.12)
