class_name VaneSentinel
extends Enemy
## Dungeon 3 mini-boss. Fought with the sword. Front vane hits deflect while
## spinning; the back and the pauses take damage. 16 HP, 3 phases.
## Clap, Sweep, and Charge each use a real AttackHitbox shape.

const HP := 16
const CLAP_SIZE := Vector2(360, 96)
const SWEEP_RADIUS := 168.0
const CHARGE_SIZE := Vector2(144, 120)

enum Phase { CLAP_TELL, CLAP, CLAP_OPEN, SWEEP_TELL, SWEEP, SWEEP_OPEN, CHARGE_TELL, CHARGE, WOBBLE }

var _phase: Phase = Phase.CLAP_TELL
var _time: float = 0.55
var _facing: Vector2 = Vector2.DOWN
var _hit: bool = false
var _pair_left: int = 0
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
	knockback_speed = 180.0
	_attack_box = EnemyAttackBox.new()
	_attack_box.set_rect(CLAP_SIZE, Vector2(CLAP_SIZE.x * 0.5, 0.0), _facing.angle())
	add_child(_attack_box)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	var player := _player()
	if player != null and _phase != Phase.CLAP and _phase != Phase.CHARGE:
		var to_p := player.global_position - global_position
		if to_p.length() > 1.0:
			_facing = to_p.normalized()
			_sprite_node.flip_h = _facing.x > 0.0
	_time -= delta
	match _phase:
		Phase.CLAP_TELL:
			_attack_box.set_active(false)
			_attack_box.set_rect(CLAP_SIZE, Vector2(CLAP_SIZE.x * 0.5, 0.0), _facing.angle())
			velocity = Vector2.ZERO
			_sprite_node.play(&"tell")
			if _time <= 0.0:
				_phase = Phase.CLAP
				_time = 0.25
				_hit = false
		Phase.CLAP:
			_attack_box.set_rect(CLAP_SIZE, Vector2(CLAP_SIZE.x * 0.5, 0.0), _facing.angle())
			_attack_box.set_active(true)
			if not _hit and _attack_box.hits_player(player):
				_hit = true
				player.take_damage(1, global_position)
				player.global_position += _facing * 96.0
			if _time <= 0.0:
				_attack_box.set_active(false)
				_phase = Phase.CLAP_OPEN
				_time = 1.0
				_sprite_node.play(&"idle")
		Phase.CLAP_OPEN:
			_attack_box.set_active(false)
			if _time <= 0.0:
				if health <= 10 and _pair_left > 0:
					_pair_left -= 1
					_phase = Phase.CLAP_TELL
					_time = 0.45
				else:
					_begin_sweep()
		Phase.SWEEP_TELL:
			_attack_box.set_active(false)
			_attack_box.set_circle(SWEEP_RADIUS)
			_sprite_node.modulate = Color(1.2, 1.15, 0.85)
			if _time <= 0.0:
				_sprite_node.modulate = Color.WHITE
				_phase = Phase.SWEEP
				_time = 0.25
				_hit = false
		Phase.SWEEP:
			_attack_box.set_circle(SWEEP_RADIUS)
			_attack_box.set_active(true)
			if not _hit and _attack_box.hits_player(player):
				_hit = true
				player.take_damage(1, global_position)
			if _time <= 0.0:
				_attack_box.set_active(false)
				_phase = Phase.SWEEP_OPEN
				_time = 0.9
		Phase.SWEEP_OPEN:
			_attack_box.set_active(false)
			if _time <= 0.0:
				_begin_next()
		Phase.CHARGE_TELL:
			_attack_box.set_active(false)
			_attack_box.set_rect(CHARGE_SIZE)
			_sprite_node.modulate = Color(1.15, 0.9, 0.9)
			if _time <= 0.0:
				_sprite_node.modulate = Color.WHITE
				_phase = Phase.CHARGE
				_time = 0.55
				_hit = false
		Phase.CHARGE:
			velocity = _facing * 840.0
			move_and_slide()
			_attack_box.set_rect(CHARGE_SIZE)
			_attack_box.set_active(true)
			if not _hit and _attack_box.hits_player(player):
				_hit = true
				player.take_damage(1, global_position)
			if _time <= 0.0 or get_slide_collision_count() > 0:
				_attack_box.set_active(false)
				velocity = Vector2.ZERO
				_phase = Phase.WOBBLE
				_time = 1.2
		Phase.WOBBLE:
			_attack_box.set_active(false)
			if _time <= 0.0:
				_begin_next()


func receive_gust(_dir: Vector2, item: ItemData) -> void:
	if is_dead or item == null or not item.galeleaf_fan:
		return
	if _attack_box != null:
		_attack_box.set_active(false)
	_phase = Phase.CLAP_OPEN
	_time = 1.2
	_sprite_node.play(&"idle")
	_sprite_node.modulate = Color(0.85, 0.95, 1.15)


func take_damage(amount: int, from_dir: Vector2 = Vector2.ZERO, source: ItemData = null) -> void:
	if is_dead or amount <= 0:
		return
	if source != null:
		_sprite_node.modulate = Color(1.3, 1.3, 1.3)
		return
	var spinning := _phase == Phase.CLAP_TELL or _phase == Phase.CLAP or _phase == Phase.SWEEP or _phase == Phase.CHARGE
	if spinning and from_dir.dot(_facing) < -0.2:
		_sprite_node.modulate = Color(1.3, 1.3, 1.3)
		return
	super.take_damage(amount, from_dir, source)


func _begin_sweep() -> void:
	_phase = Phase.SWEEP_TELL
	_time = 0.4 if health <= 10 else 0.45


func _begin_next() -> void:
	if health <= 5:
		_phase = Phase.CHARGE_TELL
		_time = 0.4
		return
	_phase = Phase.CLAP_TELL
	_time = 0.55
	_pair_left = 1 if health <= 10 else 0


func _player() -> Player:
	var scene := get_tree().current_scene if get_tree() != null else null
	if scene == null:
		return null
	return scene.get_node_or_null("Player") as Player
