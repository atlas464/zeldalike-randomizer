class_name WindLift
extends Node2D
## Upper-terrace lift. Starts only when its wheel is spun with the Galeleaf Fan,
## then runs both ways.

@export_file("*.tscn") var target_scene_path: String = ""
@export var arrival_marker: String = ""
@export var arrival_facing: Vector2 = Vector2.ZERO
## Flag of the wind wheel that starts this lift.
@export var wheel_flag: String = ""
@export var going_up: bool = true

var _busy: bool = false

@onready var _art: Sprite2D = $Art
@onready var _sense: Area2D = $Sense

const PROPS := preload("res://art/dungeon3/sunbleached_sky_shrine_props.png")


func _ready() -> void:
	add_to_group("wind_lifts")
	_paint()
	_sense.body_entered.connect(_on_body_entered)


func refresh() -> void:
	_paint()


func is_started() -> bool:
	return wheel_flag != "" and Game.has_flag(wheel_flag)


func _on_body_entered(body: Node) -> void:
	if _busy or not is_started() or target_scene_path == "":
		return
	var player := body as Player
	if player == null:
		return
	_busy = true
	Game.remember_equipment(player)
	Game.arrival_marker = arrival_marker
	Game.arrival_facing = arrival_facing
	get_tree().call_deferred("change_scene_to_file", target_scene_path)


func _paint() -> void:
	if _art == null:
		return
	_art.texture = PROPS
	_art.region_enabled = true
	_art.region_rect = Rect2(0, 48, 16, 16) if going_up else Rect2(16, 48, 16, 16)
	_art.modulate = Color.WHITE if is_started() else Color(0.7, 0.7, 0.7)
