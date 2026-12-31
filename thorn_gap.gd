class_name ThornGap
extends Area2D
## A thorn-bed gap. Falling in deals 1 damage and returns the hero to the
## ledge they fell from, so a gap never strands the player (I8).

@export var size: Vector2 = Vector2(288, 288)

var _safe: Vector2 = Vector2.ZERO
var _busy: bool = false

@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	var rect := RectangleShape2D.new()
	rect.size = size
	_shape.shape = rect
	body_entered.connect(_on_body_entered)


func _physics_process(_delta: float) -> void:
	if _busy:
		return
	var player := _player()
	if player == null:
		return
	if not overlaps_body(player):
		_safe = player.global_position


func _on_body_entered(body: Node) -> void:
	var player := body as Player
	if player == null or _busy:
		return
	_busy = true
	player.take_damage(1, global_position)
	var dest := _safe
	if dest == Vector2.ZERO:
		dest = player.global_position + Vector2(0, 144)
	player.global_position = dest
	_busy = false


func _player() -> Player:
	for body in get_overlapping_bodies():
		var player := body as Player
		if player != null:
			return player
	var scene := get_tree().current_scene if get_tree() != null else null
	if scene == null:
		return null
	return scene.get_node_or_null("Player") as Player
