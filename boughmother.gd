class_name Boughmother
extends Enemy
## Dungeon 2 boss. The bark body ignores hits until a pulled seed pod opens
## the petals. Sword or Vine Whip hits on the open core deal 1. Needs the
## Vine Whip, so the room must stay unreachable without it.

const HP := 18
const OPEN_TIME := 5.0

var _open_left: float = 0.0
var _attack_wait: float = 1.6
var _pull_left: float = 0.0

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
	_paint()


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	velocity = Vector2.ZERO
	if _open_left > 0.0:
		_open_left -= delta
		if _open_left <= 0.0:
			_paint()
	_attack_wait -= delta
	if _attack_wait <= 0.0:
		_attack()
	if _pull_left > 0.0:
		_pull_left -= delta
		var player := _player()
		if player != null and not player.is_hopping():
			var toward := (global_position - player.global_position).normalized()
			player.global_position += toward * 168.0 * delta


func open_core(extra: float = 0.0) -> void:
	if is_dead:
		return
	_open_left = OPEN_TIME + extra
	_paint()


func take_damage(amount: int, from_dir: Vector2 = Vector2.ZERO, source: ItemData = null) -> void:
	if is_dead or amount <= 0:
		return
	if _open_left <= 0.0:
		_sprite_node.modulate = Color(1.25, 1.25, 1.25)
		return
	if source != null and source.vine_whip and health <= 12:
		open_core(1.5)
	super.take_damage(amount, from_dir, source)
	_paint()


func _attack() -> void:
	var player := _player()
	var phase := 1
	if health <= 6:
		phase = 3
	elif health <= 12:
		phase = 2
	_attack_wait = 1.1 if phase == 3 else (1.4 if phase == 2 else 1.8)
	if player == null:
		return
	if global_position.distance_to(player.global_position) <= 216.0:
		player.take_damage(1, global_position)
	if phase >= 2 and global_position.distance_to(player.global_position) <= 540.0:
		player.take_damage(1, global_position)
	if phase >= 2:
		_retract_branch(phase)
	if phase >= 3:
		_pull_left = 0.7
	if _open_left <= 0.0:
		get_tree().call_group("boss_seed_pods", "reset_pod")


func _retract_branch(phase: int) -> void:
	var anchors := get_tree().get_nodes_in_group("swing_anchors")
	if anchors.is_empty():
		return
	var pick := anchors[0] if phase == 2 else anchors[anchors.size() - 1]
	if pick != null:
		pick.set("_open", false)
		if pick.has_method("_paint"):
			pick._paint()
		get_tree().create_timer(2.4).timeout.connect(func() -> void:
			if is_instance_valid(pick):
				pick.set("_open", true)
				if pick.has_method("_paint"):
					pick._paint()
		)


func _paint() -> void:
	if health <= 6:
		_sprite_node.play(&"phase3")
	elif health <= 12 or _open_left > 0.0:
		_sprite_node.play(&"phase2")
	else:
		_sprite_node.play(&"idle")


func _player() -> Player:
	var scene := get_tree().current_scene if get_tree() != null else null
	if scene == null:
		return null
	return scene.get_node_or_null("Player") as Player
