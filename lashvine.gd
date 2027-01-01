class_name Lashvine
extends Enemy
## Dungeon 2 rooted reach attacker. Winds up for 0.5 s, lashes a 336x60
## rectangle along its facing for 1 damage, then recovers. Emberseed deals 2
## and interrupts.

const RANGE := 336.0
const LASH_THICKNESS := 60.0
const TELL := 0.5
const LASH := 0.25
const RECOVER := 0.8

enum Phase { IDLE, TELLING, LASHING, RECOVERING }

var _phase: Phase = Phase.IDLE
var _time: float = 0.0
var _dir: Vector2 = Vector2.DOWN
var _hit: bool = false
var _attack_box: EnemyAttackBox

@onready var _sprite_node: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	super._ready()
	if is_dead:
		return
	max_health = 5
	health = 5
	_pips.max_value = 5
	_pips.value = health
	contact_damage = 1
	knockback_speed = 0.0
	_attack_box = EnemyAttackBox.new()
	_attack_box.set_rect(Vector2(RANGE, LASH_THICKNESS), Vector2(RANGE * 0.5, 0.0), _dir.angle())
	add_child(_attack_box)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	velocity = Vector2.ZERO
	var player := _player()
	match _phase:
		Phase.IDLE:
			_attack_box.set_active(false)
			_sprite_node.play(&"idle")
			if player != null and global_position.distance_to(player.global_position) <= RANGE:
				_dir = _snap(player.global_position - global_position)
				_attack_box.set_rect(Vector2(RANGE, LASH_THICKNESS), Vector2(RANGE * 0.5, 0.0), _dir.angle())
				_phase = Phase.TELLING
				_time = TELL
				_sprite_node.play(&"windup")
		Phase.TELLING:
			_attack_box.set_active(false)
			_time -= delta
			if _time <= 0.0:
				_phase = Phase.LASHING
				_time = LASH
				_hit = false
		Phase.LASHING:
			_attack_box.set_active(true)
			_time -= delta
			if not _hit and _attack_box.hits_player(player):
				_hit = true
				player.take_damage(1, global_position)
			if _time <= 0.0:
				_attack_box.set_active(false)
				_phase = Phase.RECOVERING
				_time = RECOVER
				_sprite_node.play(&"idle")
		Phase.RECOVERING:
			_attack_box.set_active(false)
			_time -= delta
			if _time <= 0.0:
				_phase = Phase.IDLE


func take_damage(amount: int, from_dir: Vector2 = Vector2.ZERO, source: ItemData = null) -> void:
	if source != null and source.ignites_fire:
		amount = maxi(amount, 2)
		_phase = Phase.RECOVERING
		_time = RECOVER
		if _attack_box != null:
			_attack_box.set_active(false)
	super.take_damage(amount, from_dir, source)


func _snap(dir: Vector2) -> Vector2:
	if absf(dir.x) >= absf(dir.y):
		return Vector2.RIGHT if dir.x > 0.0 else Vector2.LEFT
	return Vector2.DOWN if dir.y > 0.0 else Vector2.UP


func _player() -> Player:
	var scene := get_tree().current_scene if get_tree() != null else null
	if scene == null:
		return null
	return scene.get_node_or_null("Player") as Player
