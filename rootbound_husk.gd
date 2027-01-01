class_name RootboundHusk
extends Enemy
## Heavy bruiser. Lumbers toward the hero and slams a short shockwave.
## A Galeleaf Fan gust staggers it. Sword always works.

const HP := 6
const SPEED := 180.0
const TELL := 0.45
const SLAM_RADIUS := 156.0
const SLAM_ACTIVE := 0.15
const ROOT := 1.0
const STAGGER := 0.8

enum Phase { WALK, TELLING, SLAM, ROOT, STAGGER }

var _phase: Phase = Phase.WALK
var _time: float = 0.0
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
	_attack_box = EnemyAttackBox.new()
	_attack_box.set_circle(SLAM_RADIUS)
	add_child(_attack_box)


func receive_gust(dir: Vector2, _item: ItemData) -> void:
	if is_dead:
		return
	global_position += dir.normalized() * 96.0
	_phase = Phase.STAGGER
	_time = STAGGER
	velocity = Vector2.ZERO
	if _attack_box != null:
		_attack_box.set_active(false)


func _physics_process(_delta: float) -> void:
	if is_dead:
		return
	var dt := get_physics_process_delta_time()
	var player := _player()
	match _phase:
		Phase.WALK:
			_attack_box.set_active(false)
			_sprite_node.play(&"idle")
			if player == null:
				velocity = Vector2.ZERO
				return
			var to_player := player.global_position - global_position
			if to_player.length() <= 132.0:
				_phase = Phase.TELLING
				_time = TELL
				_sprite_node.play(&"tell")
				velocity = Vector2.ZERO
			else:
				velocity = to_player.normalized() * SPEED
				move_and_slide()
		Phase.TELLING:
			_attack_box.set_active(false)
			_time -= dt
			if _time <= 0.0:
				_phase = Phase.SLAM
				_time = SLAM_ACTIVE
				_hit = false
		Phase.SLAM:
			_attack_box.set_active(true)
			if not _hit and _attack_box.hits_player(player):
				_hit = true
				player.take_damage(1, global_position)
			_time -= dt
			if _time <= 0.0:
				_attack_box.set_active(false)
				_phase = Phase.ROOT
				_time = ROOT
		Phase.ROOT:
			_attack_box.set_active(false)
			velocity = Vector2.ZERO
			_time -= dt
			if _time <= 0.0:
				_phase = Phase.WALK
				_sprite_node.play(&"idle")
		Phase.STAGGER:
			_attack_box.set_active(false)
			_sprite_node.modulate = Color(0.8, 0.9, 1.0)
			_time -= dt
			if _time <= 0.0:
				_sprite_node.modulate = Color.WHITE
				_phase = Phase.WALK


func _player() -> Player:
	var scene := get_tree().current_scene if get_tree() != null else null
	if scene == null:
		return null
	return scene.get_node_or_null("Player") as Player
