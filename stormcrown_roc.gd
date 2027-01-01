class_name StormcrownRoc
extends Enemy
## Dungeon 3 boss. Flies until a side wheel is spun with the Galeleaf Fan,
## then grounds for a few seconds. Sword hits only while grounded. 24 HP.
## Attacks use an EnemyAttackBox shape: grounded wing buffet r216; airborne
## directional gale sweep 360x144 (replacing the old 480 px room-wide circle).

const HP := 24
const GROUND_TIME := 5.0
const GROUND_RADIUS := 216.0
const GALE_SIZE := Vector2(360, 144)
const ATTACK_ACTIVE := 0.2

var _ground_left: float = 0.0
var _attack_wait: float = 1.6
var _gustwings_called: int = 0
var _attack_active: float = 0.0
var _attack_hit: bool = false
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
	knockback_speed = 0.0
	_attack_box = EnemyAttackBox.new()
	_attack_box.set_circle(GROUND_RADIUS)
	add_child(_attack_box)
	_paint()


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	velocity = Vector2.ZERO
	if _any_wheel_spun() and _ground_left <= 0.0:
		ground()
	if _ground_left > 0.0:
		_ground_left -= delta
		if _ground_left <= 0.0:
			_reset_wheels()
			_paint()
	if _attack_active > 0.0:
		_attack_active -= delta
		var p := _player()
		if not _attack_hit and _attack_box.hits_player(p):
			_attack_hit = true
			p.take_damage(1, global_position)
		if _attack_active <= 0.0:
			_attack_box.set_active(false)
	_attack_wait -= delta
	if _attack_wait <= 0.0:
		_attack()
	_paint()


func ground(extra: float = 0.0) -> void:
	if is_dead:
		return
	_ground_left = GROUND_TIME + extra
	_paint()


func take_damage(amount: int, from_dir: Vector2 = Vector2.ZERO, source: ItemData = null) -> void:
	if is_dead or amount <= 0:
		return
	if _ground_left <= 0.0:
		_sprite_node.modulate = Color(1.25, 1.25, 1.25)
		return
	if source != null and source.galeleaf_fan and health <= 16:
		ground(1.0)
		return
	if source != null and not source.galeleaf_fan:
		return
	super.take_damage(amount, from_dir, source)


func _attack() -> void:
	var player := _player()
	var phase := 1
	if health <= 8:
		phase = 3
	elif health <= 16:
		phase = 2
	_attack_wait = 1.0 if phase == 3 else (1.3 if phase == 2 else 1.7)
	if player == null:
		return
	if _ground_left > 0.0:
		_attack_box.set_circle(GROUND_RADIUS)
	else:
		var dir := (player.global_position - global_position).normalized()
		if dir.length() < 0.01:
			dir = Vector2.DOWN
		_attack_box.set_rect(GALE_SIZE, Vector2(GALE_SIZE.x * 0.5, 0.0), dir.angle())
	_attack_box.set_active(true)
	_attack_active = ATTACK_ACTIVE
	_attack_hit = false
	if _attack_box.hits_player(player):
		_attack_hit = true
		player.take_damage(1, global_position)
	if phase >= 2 and _gustwings_called < 2:
		_call_gustwing()


func _call_gustwing() -> void:
	var host := get_parent()
	if host == null:
		return
	var packed := load("res://gustwing.tscn") as PackedScene
	if packed == null:
		return
	var bird := packed.instantiate()
	bird.name = "GustwingAdd%d" % _gustwings_called
	host.add_child(bird)
	(bird as Node2D).global_position = global_position + Vector2(-240 if _gustwings_called == 0 else 240, 144)
	_gustwings_called += 1


func _any_wheel_spun() -> bool:
	for node in get_tree().get_nodes_in_group("wind_wheels"):
		var wheel := node as WindWheel
		if wheel != null and wheel.is_spun:
			return true
	return false


func _reset_wheels() -> void:
	for node in get_tree().get_nodes_in_group("wind_wheels"):
		var wheel := node as WindWheel
		if wheel == null:
			continue
		wheel.is_spun = false
		Game.set_flag(wheel.get_flag_id(), false)
		wheel._paint()


func _paint() -> void:
	if health <= 8:
		_sprite_node.play(&"phase3")
	elif _ground_left > 0.0:
		_sprite_node.play(&"grounded")
	else:
		_sprite_node.play(&"idle")


func _player() -> Player:
	var scene := get_tree().current_scene if get_tree() != null else null
	if scene == null:
		return null
	return scene.get_node_or_null("Player") as Player
