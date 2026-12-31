class_name Briarheart
extends Enemy
## Dungeon 1 boss. Vine armor ignores the sword. An Emberseed hit, or both
## room braziers lit, burns the armor off for 6 seconds so the core can be
## hit. Phase 2 (6 health and under) sweeps faster and sends vine hazards
## that snuff the braziers. An Emberseed hit on the exposed core stuns it.
## Draft numbers are from DUNGEON_1.md.

const EMBERSEED := preload("res://items/emberseed.tres")
const HAZARD_SCENE := preload("res://briar_hazard.tscn")
const EXPOSE_TIME := 6.0
const STUN_TIME := 0.8

@export var brazier_a: NodePath
@export var brazier_b: NodePath

var _exposed: bool = false
var _expose_left: float = 0.0
var _stun_left: float = 0.0
var _attack_wait: float = 1.4
var _attack_index: int = 0

@onready var _sprite_node: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	super._ready()
	if is_dead:
		return
	_sprite_node.scale = Vector2(6, 6)
	for path in [brazier_a, brazier_b]:
		var brazier := get_node_or_null(path) as Brazier
		if brazier != null and not brazier.lit_changed.is_connected(_on_brazier_lit):
			brazier.lit_changed.connect(_on_brazier_lit)
	_paint()


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if velocity != Vector2.ZERO:
		velocity = velocity.move_toward(Vector2.ZERO, knockback_friction * delta)
		move_and_slide()
	if _exposed:
		_expose_left -= delta
		if _expose_left <= 0.0:
			_close_armor()
	if _stun_left > 0.0:
		_stun_left -= delta
		_sprite_node.modulate = Color(1.35, 1.15, 0.55)
		if _stun_left <= 0.0:
			_paint()
		return
	_attack_wait -= delta
	if _attack_wait <= 0.0:
		_attack()


func take_damage(amount: int, from_dir: Vector2 = Vector2.ZERO, source: ItemData = null) -> void:
	if is_dead or amount <= 0:
		return
	var from_seed := Game.same_item(source, EMBERSEED)
	if not _exposed:
		if from_seed:
			_open_armor()
		else:
			_reject()
		return
	if source != null and not from_seed:
		_reject()
		return
	super.take_damage(amount, from_dir, source)
	if is_dead:
		return
	if from_seed and health <= 6:
		_stun_left = STUN_TIME


func _on_brazier_lit(_is_lit: bool) -> void:
	if is_dead or _exposed:
		return
	if _both_lit():
		_open_armor()


func _both_lit() -> bool:
	var first := get_node_or_null(brazier_a) as Brazier
	var second := get_node_or_null(brazier_b) as Brazier
	return first != null and second != null and first.is_lit and second.is_lit


func _open_armor() -> void:
	_exposed = true
	_expose_left = EXPOSE_TIME
	_paint()


func _close_armor() -> void:
	_exposed = false
	_expose_left = 0.0
	for path in [brazier_a, brazier_b]:
		var brazier := get_node_or_null(path) as Brazier
		if brazier != null and brazier.is_lit:
			brazier.extinguish()
	_paint()


func _phase_two() -> bool:
	return health <= 6


func _attack() -> void:
	_attack_index += 1
	if _phase_two() and _attack_index % 2 == 0:
		_spawn_hazards()
		_attack_wait = 1.15
		return
	_spawn_sweep()
	_attack_wait = 1.15 if _phase_two() else 2.1


func _spawn_sweep() -> void:
	var sweep := BriarSweep.new()
	sweep.direction = _aim()
	sweep.warn_time = 0.45 if _phase_two() else 0.75
	sweep.rotation = sweep.direction.angle()
	sweep.position = position
	sweep.z_index = 2
	var room := get_parent()
	if room != null:
		room.add_child(sweep)


func _spawn_hazards() -> void:
	var targets: Array[Brazier] = []
	for path in [brazier_a, brazier_b]:
		var brazier := get_node_or_null(path) as Brazier
		if brazier != null:
			targets.append(brazier)
	if targets.is_empty():
		return
	var count := 2 if targets.size() > 1 and randf() < 0.5 else 1
	for i in count:
		var brazier: Brazier = targets[i % targets.size()]
		var hazard := HAZARD_SCENE.instantiate() as BriarHazard
		var aim := brazier.global_position - global_position
		hazard.direction = aim.normalized() if aim.length() > 1.0 else Vector2.RIGHT
		hazard.position = position
		var room := get_parent()
		if room != null:
			room.add_child(hazard)


func _aim() -> Vector2:
	var room := get_parent()
	if room == null:
		return Vector2.DOWN
	var player := room.get_node_or_null("Player") as Player
	if player == null:
		return Vector2.DOWN
	var aim := player.global_position - global_position
	if aim.length() < 1.0:
		return Vector2.DOWN
	return aim.normalized()


func _paint() -> void:
	if _sprite_node == null:
		return
	_sprite_node.modulate = Color.WHITE
	if _sprite_node.sprite_frames != null and _sprite_node.sprite_frames.has_animation("exposed"):
		_sprite_node.play("exposed" if _exposed else "idle")
	else:
		_sprite_node.play("idle")


func _reject() -> void:
	if _sprite_node == null:
		return
	_sprite_node.modulate = Color(0.55, 0.55, 0.7)
	var tween := create_tween()
	tween.tween_property(_sprite_node, "modulate", Color.WHITE, 0.12)
