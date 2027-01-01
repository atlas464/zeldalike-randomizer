class_name Gustwing
extends Enemy
## Wind-lane flier. Glides back and forth, dives when the hero is in the lane.
## A Galeleaf Fan gust pushes it off the lane and stuns it. Sword always works.

const HP := 5
const SPEED := 330.0
const TELL := 0.45
const CLIMB := 0.8
const STUN := 1.0
const DIVE_SIZE := Vector2(132, 84)

@export var lane_span: float = 480.0

enum Phase { GLIDE, TELLING, DIVE, CLIMB, STUNNED }

var _phase: Phase = Phase.GLIDE
var _time: float = 0.0
var _dir: float = 1.0
var _origin: Vector2 = Vector2.ZERO
var _hit: bool = false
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
	_origin = position
	_attack_box = EnemyAttackBox.new()
	_attack_box.set_rect(DIVE_SIZE, Vector2(0, -42))
	add_child(_attack_box)


func receive_gust(dir: Vector2, _item: ItemData) -> void:
	if is_dead:
		return
	global_position += dir.normalized() * 120.0
	_phase = Phase.STUNNED
	_time = STUN
	velocity = Vector2.ZERO
	if _attack_box != null:
		_attack_box.set_active(false)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	var player := _player()
	match _phase:
		Phase.GLIDE:
			_attack_box.set_active(false)
			_sprite_node.play(&"idle")
			position.x += _dir * SPEED * delta
			if absf(position.x - _origin.x) >= lane_span:
				_dir *= -1.0
			if player != null and absf(player.global_position.y - global_position.y) <= 108.0:
				var ahead := (player.global_position.x - global_position.x) * _dir
				if ahead > 0.0 and ahead < 288.0:
					_phase = Phase.TELLING
					_time = TELL
					_sprite_node.play(&"tell")
		Phase.TELLING:
			_attack_box.set_active(false)
			_time -= delta
			if _time <= 0.0:
				_phase = Phase.DIVE
				_time = 0.35
				_hit = false
		Phase.DIVE:
			_attack_box.set_active(true)
			if player != null:
				velocity = (player.global_position - global_position).normalized() * 660.0
				move_and_slide()
				if not _hit and _attack_box.hits_player(player):
					_hit = true
					player.take_damage(1, global_position)
			_time -= delta
			if _time <= 0.0:
				_attack_box.set_active(false)
				_phase = Phase.CLIMB
				_time = CLIMB
				velocity = Vector2.ZERO
		Phase.CLIMB:
			_attack_box.set_active(false)
			position.y = move_toward(position.y, _origin.y, 240.0 * delta)
			_time -= delta
			if _time <= 0.0:
				_phase = Phase.GLIDE
		Phase.STUNNED:
			_attack_box.set_active(false)
			_sprite_node.modulate = Color(0.75, 0.85, 1.0)
			_time -= delta
			if _time <= 0.0:
				_sprite_node.modulate = Color.WHITE
				_phase = Phase.GLIDE


func _player() -> Player:
	var scene := get_tree().current_scene if get_tree() != null else null
	if scene == null:
		return null
	return scene.get_node_or_null("Player") as Player
