class_name FloorPlate
extends Node2D
## Floor plate that reads whether a light block sits on it.

const PROPS := preload("res://art/dungeon3/sunbleached_sky_shrine_props.png")

signal pressed_changed(pressed: bool)

var is_pressed: bool = false

@onready var _art: Sprite2D = $Art


func _ready() -> void:
	add_to_group("floor_plates")
	refresh()


func refresh() -> void:
	var now := _block_on_plate()
	if now == is_pressed:
		_paint()
		return
	is_pressed = now
	_paint()
	pressed_changed.emit(is_pressed)
	get_tree().call_group("plate_locks", "refresh")


func _block_on_plate() -> bool:
	for node in get_tree().get_nodes_in_group("light_blocks"):
		var block := node as Node2D
		if block != null and block.global_position.distance_to(global_position) <= 8.0:
			return true
	return false


func _paint() -> void:
	if _art == null:
		return
	_art.texture = PROPS
	_art.region_enabled = true
	_art.region_rect = Rect2(96, 32, 16, 16) if is_pressed else Rect2(80, 32, 16, 16)
