class_name Beetle
extends Enemy
## Ground crawler. Paces left and right, separate from the slime dummy.

@export var patrol_distance: float = 216.0
@export var patrol_speed: float = 168.0

var _origin_x: float = 0.0
var _dir: float = 1.0
var _knockback: bool = false


func _ready() -> void:
	super._ready()
	_origin_x = position.x


func take_damage(amount: int, from_dir: Vector2 = Vector2.ZERO, source: ItemData = null) -> void:
	super.take_damage(amount, from_dir, source)
	_knockback = not is_dead


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if _knockback:
		if velocity == Vector2.ZERO:
			_knockback = false
		else:
			velocity = velocity.move_toward(Vector2.ZERO, knockback_friction * delta)
			move_and_slide()
			return
	if absf(position.x - _origin_x) > patrol_distance:
		_dir = -1.0 if position.x > _origin_x else 1.0
	velocity = Vector2(_dir * patrol_speed, 0.0)
	move_and_slide()
