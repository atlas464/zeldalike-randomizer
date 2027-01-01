class_name BriarHazard
extends Area2D
## A vine that creeps across the floor. It snuffs braziers it touches and
## burns away when a fire shot calls ignite().

const SPEED := 204.0

var direction: Vector2 = Vector2.RIGHT

var _spent: bool = false


func _ready() -> void:
	# Hurts the hero through the hurtbox (layer 6), not the solid body.
	collision_mask = PlayerHurtbox.LAYER
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)
	if direction.length() > 0.1:
		rotation = direction.angle()


func _physics_process(delta: float) -> void:
	if _spent:
		return
	position += direction * SPEED * delta
	for node in get_tree().get_nodes_in_group("braziers"):
		var brazier := node as Brazier
		if brazier != null and global_position.distance_to(brazier.global_position) < 108.0:
			brazier.extinguish()
	if position.x < 48.0 or position.x > 1872.0 or position.y < 48.0 or position.y > 1032.0:
		_burn()


func _on_body_entered(body: Node) -> void:
	var player := body as Player
	if player != null and not player.is_invulnerable():
		player.take_damage(1, global_position)


func _on_area_entered(area: Area2D) -> void:
	var player := PlayerHurtbox.player_of(area)
	if player != null and not player.is_invulnerable():
		player.take_damage(1, global_position)


func ignite() -> void:
	_burn()


func take_damage(_amount: int, _from_dir: Vector2 = Vector2.ZERO, _source: ItemData = null) -> void:
	_burn()


func _burn() -> void:
	if _spent:
		return
	_spent = true
	Game.play_sfx(preload("res://assets/audio/sfx/sfx_fire_burst.wav"))
	queue_free()
