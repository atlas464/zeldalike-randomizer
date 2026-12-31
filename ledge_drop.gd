class_name LedgeDrop
extends Node2D
## A one-way ledge. The Wall is solid from both sides, so it cannot be climbed
## from the low side. On the high side, walking into the Trigger while facing
## and pushing toward drop_direction hops the hero across drop_distance.
## With target_scene_path set, the hop leads into another room instead and the
## hero lands on arrival_marker there (cross-room shortcut).
## Shapes and art are laid out from drop_direction and length in _ready.

const HOP_SFX := preload("res://assets/audio/sfx/sfx_swing_light.ogg")
const HOP_TIME := 0.3

signal dropped

## Direction of the drop: from the high side toward the low side. Cardinal only.
@export var drop_direction: Vector2 = Vector2.LEFT
@export var drop_distance: float = 216.0
## Length of the ledge across the drop, in pixels.
@export var length: float = 192.0
## Optional: drop into another room instead of across this one.
@export_file("*.tscn") var target_scene_path: String = ""
@export var arrival_marker: String = ""
@export var arrival_facing: Vector2 = Vector2.ZERO

var _busy: bool = false
var _dir: Vector2 = Vector2.LEFT

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _wall_shape: CollisionShape2D = $Wall/CollisionShape2D
@onready var _trigger: Area2D = $Trigger
@onready var _trigger_shape: CollisionShape2D = $Trigger/CollisionShape2D


func _ready() -> void:
	_dir = _snap(drop_direction)
	var across := Vector2(absf(_dir.y), absf(_dir.x))  # axis along the ledge
	var wall := RectangleShape2D.new()
	wall.size = across * length + Vector2(absf(_dir.x), absf(_dir.y)) * 96.0
	_wall_shape.shape = wall
	var trig := RectangleShape2D.new()
	trig.size = across * (length - 24.0) + Vector2(absf(_dir.x), absf(_dir.y)) * 60.0
	_trigger_shape.shape = trig
	_trigger.position = -_dir * 72.0
	# The art is drawn for a downward drop; turn it to face drop_direction.
	_sprite.region_enabled = true
	_sprite.region_rect = Rect2(0.0, 0.0, length / 6.0, 16.0)
	_sprite.scale = Vector2(6, 6)
	_sprite.rotation = _dir.angle() - PI / 2.0


func _physics_process(_delta: float) -> void:
	if _busy:
		return
	for body in _trigger.get_overlapping_bodies():
		var player := body as Player
		if player != null and _wants_drop(player):
			_drop(player)
			return


func _wants_drop(player: Player) -> bool:
	if player.is_hopping():
		return false
	return player.facing_4 == _dir and player.move_input.dot(_dir) > 0.5


func _drop(player: Player) -> void:
	_busy = true
	Game.play_sfx(HOP_SFX)
	var landing := player.global_position + _dir * drop_distance
	player.hop_to(landing, HOP_TIME)
	await player.hop_finished
	dropped.emit()
	if target_scene_path != "":
		Game.remember_equipment(player)
		Game.arrival_marker = arrival_marker
		Game.arrival_facing = arrival_facing if arrival_facing != Vector2.ZERO else _dir
		get_tree().call_deferred("change_scene_to_file", target_scene_path)
		return
	_busy = false


static func _snap(v: Vector2) -> Vector2:
	if v == Vector2.ZERO:
		return Vector2.LEFT
	if absf(v.x) >= absf(v.y):
		return Vector2.RIGHT if v.x > 0.0 else Vector2.LEFT
	return Vector2.DOWN if v.y > 0.0 else Vector2.UP
