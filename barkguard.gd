class_name Barkguard
extends Enemy
## Dungeon 2 shield blocker. Walks toward the hero with the shield facing them.
## Frontal sword hits bounce. A side or rear hit, a bash recovery, or a Vine
## Whip pull exposes it. Shield bash deals 1 through a frontal rectangle shape.

const SPEED := 216.0
const BASH_RANGE := 144.0
const BASH_BOX_SIZE := Vector2(96, 108)
const BASH_BOX_OFFSET := Vector2(48, 0)
const TELL := 0.5
const BASH_TIME := 0.18
const RECOVER := 0.6
const EXPOSE := 3.0

var _facing: Vector2 = Vector2.LEFT
var _tell: float = 0.0
var _bash: float = 0.0
var _recover: float = 0.0
var _exposed: float = 0.0
var _bash_hit: bool = false
var _attack_box: EnemyAttackBox

@onready var _sprite_node: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	super._ready()
	if is_dead:
		return
	add_to_group("whip_pullables")
	max_health = 4
	health = 4
	_pips.max_value = 4
	_pips.value = health
	contact_damage = 1
	_attack_box = EnemyAttackBox.new()
	_attack_box.set_rect(BASH_BOX_SIZE, BASH_BOX_OFFSET, _facing.angle())
	add_child(_attack_box)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_exposed = maxf(_exposed - delta, 0.0)
	var player := _player()
	if player != null and _bash <= 0.0:
		var to_player := player.global_position - global_position
		if to_player.length() > 1.0:
			_facing = to_player.normalized()
			_sprite_node.flip_h = _facing.x > 0.0
	if _bash > 0.0:
		_bash -= delta
		velocity = _facing * 420.0
		move_and_slide()
		_attack_box.set_rect(BASH_BOX_SIZE, BASH_BOX_OFFSET, _facing.angle())
		_attack_box.set_active(true)
		if not _bash_hit and _attack_box.hits_player(player):
			_bash_hit = true
			player.take_damage(1, global_position)
		if _bash <= 0.0:
			_attack_box.set_active(false)
			_recover = RECOVER
			velocity = Vector2.ZERO
		return
	_attack_box.set_active(false)
	if _recover > 0.0:
		_recover -= delta
		velocity = Vector2.ZERO
		return
	if _tell > 0.0:
		_tell -= delta
		velocity = Vector2.ZERO
		_sprite_node.modulate = Color(1.2, 1.05, 0.7)
		_attack_box.set_rect(BASH_BOX_SIZE, BASH_BOX_OFFSET, _facing.angle())
		if _tell <= 0.0:
			_sprite_node.modulate = Color.WHITE
			_bash = BASH_TIME
			_bash_hit = false
		return
	if player != null and global_position.distance_to(player.global_position) <= BASH_RANGE:
		_tell = TELL
		velocity = Vector2.ZERO
		return
	if player != null:
		velocity = _facing * SPEED
		move_and_slide()
	else:
		velocity = Vector2.ZERO


func take_damage(amount: int, from_dir: Vector2 = Vector2.ZERO, source: ItemData = null) -> void:
	if is_dead or amount <= 0:
		return
	var frontal := from_dir.dot(_facing) < -0.25
	var open := _exposed > 0.0 or _recover > 0.0
	if frontal and not open and (source == null or not source.vine_whip):
		_sprite_node.modulate = Color(1.3, 1.3, 1.3)
		return
	if source != null and source.ignites_fire:
		_exposed = EXPOSE
		return
	super.take_damage(amount, from_dir, source)


func try_pull(player: Player) -> bool:
	if player == null or is_dead:
		return false
	_exposed = EXPOSE
	var away := (global_position - player.global_position).normalized()
	global_position = player.global_position + away * 120.0
	return true


func _player() -> Player:
	var scene := get_tree().current_scene if get_tree() != null else null
	if scene == null:
		return null
	return scene.get_node_or_null("Player") as Player
