class_name BrambleStalker
extends Enemy
## Dungeon 1 mini-boss. Sword only: the front and sides deflect, and a hit
## counts only from the rear. It alternates a straight charge and a thorn spin.
## Below half health the charge is faster. Draft numbers are from DUNGEON_1.md.

enum Phase { WINDUP, CHARGE, STUN, SPIN_WINDUP, SPIN, RECOVER }

const CHARGE_TIME := 0.9
const STUN_TIME := 1.5
const SPIN_TIME := 0.55
const RECOVER_TIME := 1.0
const CHARGE_SPEED := 660.0
const ENRAGED_SPEED := 900.0
## Default tunables. Debug mode may change the matching vars while the fight runs.
const WINDUP_TIME := 1.5
const SPIN_WINDUP := 1.2
const THORN_RADIUS := 84.0
const CONTACT_SIZE := Vector2(132, 96)
const CONTACT_OFFSET := Vector2(0, -48)
const SPRITE_SCALE := Vector2(6, 6)

var windup_time: float = WINDUP_TIME
var spin_windup: float = SPIN_WINDUP
var thorn_radius: float = THORN_RADIUS

var _phase: Phase = Phase.WINDUP
var _time: float = 0.0
var _facing: Vector2 = Vector2.DOWN
var _use_charge: bool = true
var _ring: Area2D
var _ring_shape: CollisionShape2D
var _contact_shape: CollisionShape2D
var _base_hurt_size: Vector2 = Vector2(132, 96)
var _base_contact_size: Vector2 = CONTACT_SIZE
var _base_thorn_radius: float = THORN_RADIUS
var _hitbox_scale: float = 1.0

@onready var _sprite_node: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	super._ready()
	if is_dead:
		return
	_sprite_node.scale = SPRITE_SCALE
	_shrink_contact_area()
	_store_base_shapes()
	_build_thorn_ring()
	_apply_facing_visual()
	_begin_windup()


func _process(delta: float) -> void:
	super._process(delta)
	if is_dead or _phase != Phase.SPIN or _ring == null:
		return
	for area in _ring.get_overlapping_areas():
		var player := PlayerHurtbox.player_of(area)
		if player != null and not player.is_invulnerable():
			player.take_damage(contact_damage, global_position)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if velocity.length() > 48.0 and _phase != Phase.CHARGE:
		velocity = velocity.move_toward(Vector2.ZERO, knockback_friction * delta)
		move_and_slide()
		return
	_time += delta
	match _phase:
		Phase.WINDUP:
			_paint(Color(1.0, 0.62, 0.28) if int(_time * 12.0) % 2 == 0 else Color(0.55, 0.7, 0.35))
			if _time >= windup_time:
				_begin_charge()
		Phase.CHARGE:
			velocity = _facing * _charge_speed()
			move_and_slide()
			if _time > 0.12 and _hit_wall():
				_begin_stun()
			elif _time >= (CHARGE_TIME * 0.75 if _enraged() else CHARGE_TIME):
				_finish_move()
		Phase.STUN:
			velocity = velocity.move_toward(Vector2.ZERO, knockback_friction * delta)
			move_and_slide()
			_paint(Color(0.65, 0.7, 0.85))
			if _time >= STUN_TIME:
				_finish_move()
		Phase.SPIN_WINDUP:
			_paint(Color(0.85, 0.35, 0.2) if int(_time * 14.0) % 2 == 0 else Color(0.55, 0.7, 0.35))
			if _time >= spin_windup:
				_begin_spin()
		Phase.SPIN:
			_sprite_node.rotation += delta * 14.0
			if _time >= SPIN_TIME:
				_begin_recover()
		Phase.RECOVER:
			_paint(Color(0.75, 0.85, 0.55))
			if _time >= RECOVER_TIME:
				_finish_move()


func take_damage(amount: int, from_dir: Vector2 = Vector2.ZERO, source: ItemData = null) -> void:
	if is_dead or amount <= 0:
		return
	var sword := source == null
	var from_rear := from_dir.dot(_facing) > 0.35
	if not sword or _phase == Phase.CHARGE or not from_rear:
		_deflect()
		return
	super.take_damage(amount, from_dir, source)


## Live debug: raise or lower max health and keep current health in range.
func apply_debug_max_health(value: int) -> void:
	if is_dead:
		return
	var next := maxi(value, 1)
	if next == max_health:
		_pips.max_value = max_health
		_pips.value = health
		return
	var grown := next - max_health
	max_health = next
	if grown > 0:
		health += grown
	else:
		health = mini(health, max_health)
	_pips.max_value = max_health
	_pips.value = health
	health_changed.emit(health, max_health)


## Live debug: charge windup, with spin windup kept at 80% of that time.
func apply_debug_windup(seconds: float) -> void:
	windup_time = clampf(seconds, 0.2, 4.0)
	spin_windup = windup_time * (SPIN_WINDUP / WINDUP_TIME)


## Live debug: resize the hurtbox, contact area, and thorn ring together.
func apply_hitbox_scale(scale: float) -> void:
	var next := clampf(scale, 0.25, 3.0)
	if is_equal_approx(next, _hitbox_scale) and _ring_shape != null:
		return
	_hitbox_scale = next
	_resize_rect(_hurtbox_shape, _base_hurt_size, next)
	_resize_rect(_contact_shape, _base_contact_size, next)
	thorn_radius = _base_thorn_radius * next
	if _ring_shape != null:
		var circle := _ring_shape.shape as CircleShape2D
		if circle != null:
			if not circle.resource_local_to_scene:
				circle = circle.duplicate() as CircleShape2D
				_ring_shape.shape = circle
			circle.radius = thorn_radius


func _store_base_shapes() -> void:
	var hurt := _hurtbox_shape.shape as RectangleShape2D
	if hurt != null:
		_base_hurt_size = hurt.size
	if _contact_shape != null:
		var contact := _contact_shape.shape as RectangleShape2D
		if contact != null:
			_base_contact_size = contact.size


## Contact must stay a little larger than the body so a blocked touch still hits.
func _shrink_contact_area() -> void:
	if _contact == null or _contact.get_child_count() == 0:
		return
	_contact_shape = _contact.get_child(0) as CollisionShape2D
	if _contact_shape == null:
		return
	var rect := RectangleShape2D.new()
	rect.size = CONTACT_SIZE
	_contact_shape.shape = rect
	_contact_shape.position = CONTACT_OFFSET


func _resize_rect(shape_node: CollisionShape2D, base: Vector2, scale: float) -> void:
	if shape_node == null:
		return
	var rect := shape_node.shape as RectangleShape2D
	if rect == null:
		return
	if not rect.resource_local_to_scene:
		rect = rect.duplicate() as RectangleShape2D
		shape_node.shape = rect
		rect.resource_local_to_scene = true
	rect.size = base * scale


func _build_thorn_ring() -> void:
	_ring = Area2D.new()
	_ring.name = "ThornRing"
	_ring.collision_layer = 0
	_ring.collision_mask = PlayerHurtbox.LAYER
	_ring.monitorable = false
	_ring.monitoring = false
	_ring_shape = CollisionShape2D.new()
	_ring_shape.position = CONTACT_OFFSET
	var circle := CircleShape2D.new()
	circle.radius = thorn_radius
	_ring_shape.shape = circle
	_ring.add_child(_ring_shape)
	add_child(_ring)


func _player() -> Player:
	var room := get_parent()
	if room == null:
		return null
	return room.get_node_or_null("Player") as Player


func _face_player() -> void:
	var player := _player()
	if player == null:
		return
	var toward := player.global_position - global_position
	if toward.length() < 1.0:
		return
	if absf(toward.x) >= absf(toward.y):
		_facing = Vector2.RIGHT if toward.x > 0.0 else Vector2.LEFT
	else:
		_facing = Vector2.DOWN if toward.y > 0.0 else Vector2.UP
	_apply_facing_visual()


## The beetle sheet is one downward-facing view. Rotate it so the head points
## the way the stalker faces, including up and down, so the rear stays readable.
func _apply_facing_visual() -> void:
	if _sprite_node == null:
		return
	_sprite_node.flip_h = false
	_sprite_node.flip_v = false
	# The idle art faces left, so rotate from that heading.
	_sprite_node.rotation = _facing.angle() - Vector2.LEFT.angle()


func _enraged() -> bool:
	return health <= max_health / 2


func _charge_speed() -> float:
	return ENRAGED_SPEED if _enraged() else CHARGE_SPEED


func _hit_wall() -> bool:
	for i in get_slide_collision_count():
		if get_slide_collision(i).get_collider() is StaticBody2D:
			return true
	return false


func _begin_windup() -> void:
	_phase = Phase.WINDUP
	_time = 0.0
	velocity = Vector2.ZERO
	_face_player()


func _begin_charge() -> void:
	_phase = Phase.CHARGE
	_time = 0.0
	_face_player()
	_paint(Color(0.85, 0.45, 0.2))


func _begin_stun() -> void:
	_phase = Phase.STUN
	_time = 0.0
	velocity = Vector2.ZERO


func _begin_spin() -> void:
	_phase = Phase.SPIN
	_time = 0.0
	if _ring != null:
		_ring.monitoring = true


func _begin_recover() -> void:
	_phase = Phase.RECOVER
	_time = 0.0
	_apply_facing_visual()
	if _ring != null:
		_ring.monitoring = false
	_paint(Color(0.75, 0.85, 0.55))


func _finish_move() -> void:
	_apply_facing_visual()
	if _ring != null:
		_ring.monitoring = false
	_use_charge = not _use_charge
	if _use_charge:
		_begin_windup()
	else:
		_phase = Phase.SPIN_WINDUP
		_time = 0.0
		velocity = Vector2.ZERO
		_apply_facing_visual()


func _paint(color: Color) -> void:
	if _sprite_node != null:
		_sprite_node.modulate = color


func _deflect() -> void:
	if _sprite_node == null:
		return
	_sprite_node.modulate = Color(0.55, 0.55, 0.7)
	var tween := create_tween()
	tween.tween_property(_sprite_node, "modulate", Color.WHITE, 0.12)
