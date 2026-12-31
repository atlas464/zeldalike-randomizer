class_name VineSlide
extends Node2D
## One-way vine slide. Walking into the trigger toward slide_direction hops
## the hero and can change rooms. It cannot be climbed back (R1, R8).

@export var slide_direction: Vector2 = Vector2.LEFT
@export_file("*.tscn") var target_scene_path: String = ""
@export var arrival_marker: String = ""
@export var arrival_facing: Vector2 = Vector2.ZERO

var _busy: bool = false
var _dir: Vector2 = Vector2.LEFT

@onready var _trigger: Area2D = $Trigger


func _ready() -> void:
	_dir = slide_direction
	if absf(_dir.x) >= absf(_dir.y):
		_dir = Vector2.RIGHT if _dir.x > 0.0 else Vector2.LEFT
	else:
		_dir = Vector2.DOWN if _dir.y > 0.0 else Vector2.UP


func _physics_process(_delta: float) -> void:
	if _busy:
		return
	for body in _trigger.get_overlapping_bodies():
		var player := body as Player
		if player != null and _wants(player):
			_slide(player)
			return


func _wants(player: Player) -> bool:
	if player.is_hopping():
		return false
	return player.facing_4 == _dir and player.move_input.dot(_dir) > 0.5


func _slide(player: Player) -> void:
	_busy = true
	player.hop_to(player.global_position + _dir * 168.0, 0.28, 36.0)
	await player.hop_finished
	if target_scene_path != "":
		Game.remember_equipment(player)
		Game.arrival_marker = arrival_marker
		Game.arrival_facing = arrival_facing if arrival_facing != Vector2.ZERO else _dir
		get_tree().call_deferred("change_scene_to_file", target_scene_path)
		return
	_busy = false
