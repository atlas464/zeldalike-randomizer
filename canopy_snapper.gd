class_name CanopySnapper
extends Enemy
## Dungeon 2 mini-boss. Fought with the sword. The plated head deflects hits;
## the neck and body take damage. Phase 2 adds a canopy grab.
## Each attack uses a real AttackHitbox shape tested against the hero hurtbox.

enum Phase { TELL, LUNGE, RECOVER, SWEEP_TELL, SWEEP, SWEEP_RECOVER, GRAB_TELL, GRAB }

const HP := 12
const LUNGE_SIZE := Vector2(168, 108)
const SWEEP_RADIUS := 156.0
const GRAB_SIZE := Vector2(120, 96)

var _phase: Phase = Phase.TELL
var _time: float = 0.6
var _facing: Vector2 = Vector2.LEFT
var _lunge_target: Vector2 = Vector2.ZERO
var _hit: bool = false
var _next_is_sweep: bool = false
var _attack_box: EnemyAttackBox

@onready var _sprite_node: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	super._ready()
	if is_dead:
		return
	max_health = HP
	health = HP
	_pips.max_value = HP
	_pips.value = health
	contact_damage = 1
	knockback_speed = 240.0
	_attack_box = EnemyAttackBox.new()
	_attack_box.set_rect(LUNGE_SIZE)
	add_child(_attack_box)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	var player := _player()
	_time -= delta
	match _phase:
		Phase.TELL:
			_attack_box.set_active(false)
			velocity = Vector2.ZERO
			_sprite_node.modulate = Color(1.25, 1.1, 0.75)
			if player != null:
				_facing = (player.global_position - global_position).normalized()
				_sprite_node.flip_h = _facing.x > 0.0
			_attack_box.set_rect(LUNGE_SIZE)
			if _time <= 0.0:
				_sprite_node.modulate = Color.WHITE
				_lunge_target = player.global_position if player != null else global_position + _facing * 240.0
				_phase = Phase.LUNGE
				_time = 0.45
				_hit = false
		Phase.LUNGE:
			var speed := 900.0 if health <= 6 else 660.0
			velocity = (_lunge_target - global_position).normalized() * speed
			move_and_slide()
			_attack_box.set_rect(LUNGE_SIZE)
			_attack_box.set_active(true)
			if not _hit and _attack_box.hits_player(player):
				_hit = true
				player.take_damage(1, global_position)
			if _time <= 0.0 or global_position.distance_to(_lunge_target) < 36.0:
				_attack_box.set_active(false)
				velocity = Vector2.ZERO
				_phase = Phase.RECOVER
				_time = 1.2
		Phase.RECOVER:
			_attack_box.set_active(false)
			velocity = Vector2.ZERO
			if _time <= 0.0:
				_begin_next()
		Phase.SWEEP_TELL:
			_attack_box.set_active(false)
			_attack_box.set_circle(SWEEP_RADIUS)
			velocity = Vector2.ZERO
			_sprite_node.modulate = Color(1.15, 0.85, 0.85)
			if _time <= 0.0:
				_sprite_node.modulate = Color.WHITE
				_phase = Phase.SWEEP
				_time = 0.3
				_hit = false
		Phase.SWEEP:
			_attack_box.set_circle(SWEEP_RADIUS)
			_attack_box.set_active(true)
			if not _hit and _attack_box.hits_player(player):
				_hit = true
				player.take_damage(1, global_position)
			if _time <= 0.0:
				_attack_box.set_active(false)
				_phase = Phase.SWEEP_RECOVER
				_time = 1.0
		Phase.SWEEP_RECOVER:
			_attack_box.set_active(false)
			if _time <= 0.0:
				_begin_next()
		Phase.GRAB_TELL:
			_attack_box.set_active(false)
			visible = false
			if player != null:
				_lunge_target = player.global_position
			if _time <= 0.0:
				visible = true
				global_position = _lunge_target
				_phase = Phase.GRAB
				_time = 0.25
				_hit = false
		Phase.GRAB:
			_attack_box.set_rect(GRAB_SIZE)
			_attack_box.set_active(true)
			if not _hit and _attack_box.hits_player(player):
				_hit = true
				player.take_damage(1, global_position)
			if _time <= 0.0:
				_attack_box.set_active(false)
				_phase = Phase.RECOVER
				_time = 1.0


func take_damage(amount: int, from_dir: Vector2 = Vector2.ZERO, source: ItemData = null) -> void:
	if is_dead or amount <= 0:
		return
	if source != null:
		_sprite_node.modulate = Color(1.3, 1.3, 1.3)
		return
	if from_dir.dot(_facing) < -0.2:
		_sprite_node.modulate = Color(1.3, 1.3, 1.3)
		return
	super.take_damage(amount, from_dir, source)


func _begin_next() -> void:
	if health <= 6 and randf() < 0.34:
		_phase = Phase.GRAB_TELL
		_time = 0.8
		return
	if _next_is_sweep:
		_phase = Phase.SWEEP_TELL
		_time = 0.5
	else:
		_phase = Phase.TELL
		_time = 0.45 if health <= 6 else 0.6
	_next_is_sweep = not _next_is_sweep


func _player() -> Player:
	var scene := get_tree().current_scene if get_tree() != null else null
	if scene == null:
		return null
	return scene.get_node_or_null("Player") as Player
