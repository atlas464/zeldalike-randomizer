class_name EmberseedProjectile
extends Area2D
## A straight fire shot. Flies in one direction until it touches a wall, a
## fire-reactive prop, or an enemy, or reaches the item's fire_range. Then it
## bursts: enemies in the burst take fire_damage, and when the item row has
## ignites_fire, anything with ignite() (vines, braziers, pods) catches fire.
## Speed, range, damage, and art all come from the item's table row.

const BURST_SFX := preload("res://assets/audio/sfx/sfx_fire_burst.wav")
## Physics layers the shot and burst check: world bodies (1) and enemy hurtboxes (16).
const BURST_MASK := 1 | 16
## Radius of the shot itself when checking for impact.
const HIT_RADIUS := 24.0

signal burst(at: Vector2)

var _direction: Vector2 = Vector2.RIGHT
var _speed: float = 1020.0
var _range_left: float = 576.0
var _damage: int = 1
var _burst_radius: float = 72.0
var _ignites: bool = true
var _source: ItemData
var _spent: bool = false

@onready var _seed: Sprite2D = $Seed
@onready var _flash: Sprite2D = $Burst
@onready var _shape: CollisionShape2D = $CollisionShape2D


func launch(direction: Vector2, item: ItemData) -> void:
	_direction = direction.normalized() if direction != Vector2.ZERO else Vector2.DOWN
	if item == null:
		return
	_source = item
	_speed = item.projectile_speed
	_range_left = item.fire_range
	_damage = item.fire_damage
	_burst_radius = item.burst_radius
	_ignites = item.ignites_fire
	if item.projectile_texture != null:
		$Seed.texture = item.projectile_texture


func _ready() -> void:
	_flash.visible = false


func _physics_process(delta: float) -> void:
	if _spent:
		return
	# Step in small slices and query the space directly, so the shot never
	# tunnels through a thin vine or misses a static prop.
	var travel := _speed * delta
	var slices := maxi(ceili(travel / HIT_RADIUS), 1)
	for i in slices:
		var step := travel / slices
		position += _direction * step
		_range_left -= step
		if _touching_something():
			explode()
			return
	_seed.rotation += 12.0 * delta
	if _range_left <= 0.0 or position.x < 72.0 or position.x > 1848.0 or position.y < 72.0 or position.y > 1008.0:
		explode()


## True when the shot overlaps a world body or a damageable hurtbox.
func _touching_something() -> bool:
	for hit in _query(HIT_RADIUS, 8):
		var collider := hit.get("collider") as Node
		if collider == null or collider == self:
			continue
		# Walls and other solid bodies stop the shot. Areas count only when
		# they belong to something the fire can burn or damage.
		if not collider is Area2D:
			return true
		var target := _target_of(collider)
		if target != null and (target.has_method("ignite") or target.has_method("take_damage")):
			return true
	return false


func _query(radius: float, max_results: int) -> Array[Dictionary]:
	var circle := CircleShape2D.new()
	circle.radius = radius
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0.0, global_position)
	query.collision_mask = BURST_MASK
	query.collide_with_bodies = true
	query.collide_with_areas = true
	return get_world_2d().direct_space_state.intersect_shape(query, max_results)


## Bursts at the current position. Safe to call more than once.
func explode() -> void:
	if _spent:
		return
	_spent = true
	_shape.set_deferred("disabled", true)
	_apply_burst()
	burst.emit(global_position)
	Game.play_sfx(BURST_SFX)
	_seed.visible = false
	_flash.visible = true
	_flash.frame = 0
	var t := create_tween()
	t.tween_property(_flash, "frame", _flash.hframes - 1, 0.18)
	t.tween_property(_flash, "modulate:a", 0.0, 0.08)
	t.tween_callback(queue_free)


func _apply_burst() -> void:
	if not is_inside_tree():
		return
	var done := {}
	for hit in _query(_burst_radius, 32):
		var collider: Object = hit.get("collider")
		var target: Node = _target_of(collider as Node)
		if target == null or target is Player or target == self:
			continue
		var id := target.get_instance_id()
		if done.has(id):
			continue
		done[id] = true
		if _ignites and target.has_method("ignite"):
			target.ignite()
		elif target.has_method("take_damage"):
			target.take_damage(_damage, _direction, _source)


## Walk up from a hurtbox or a drop to the node that can burn or take a hit.
## A drop added at runtime has no owner, so the area itself must count.
func _target_of(node: Node) -> Node:
	var current := node
	while current != null and current != self:
		if current is Player:
			return null
		if current.has_method("ignite") or current.has_method("take_damage"):
			return current
		current = current.get_parent()
	return null
