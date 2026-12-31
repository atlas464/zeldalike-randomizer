class_name CaveBat
extends Enemy
## Flier. Circles a small patch of air until knocked back.

@export var hover_radius: float = 132.0
@export var hover_speed: float = 1.6

var _origin: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _knockback: bool = false


func _ready() -> void:
	super._ready()
	_origin = position


func take_damage(amount: int, from_dir: Vector2 = Vector2.ZERO, source: ItemData = null) -> void:
	super.take_damage(amount, from_dir, source)
	_knockback = not is_dead


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if _knockback:
		if velocity == Vector2.ZERO:
			_knockback = false
			_origin = position
		else:
			velocity = velocity.move_toward(Vector2.ZERO, knockback_friction * delta)
			move_and_slide()
			return
	_time += delta
	var target := _origin + Vector2(sin(_time * hover_speed) * hover_radius, cos(_time * hover_speed * 0.7) * 48.0)
	velocity = (target - position) * 3.0
	move_and_slide()
