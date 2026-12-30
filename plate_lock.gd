class_name PlateLock
extends Node
## Reveals a chest when every listed floor plate is pressed.

@export var plate_paths: Array[NodePath] = []
@export var reward_path: NodePath


func _ready() -> void:
	add_to_group("plate_locks")
	refresh()


func refresh() -> void:
	var all_pressed := not plate_paths.is_empty()
	for path in plate_paths:
		var plate := get_node_or_null(path) as FloorPlate
		if plate == null or not plate.is_pressed:
			all_pressed = false
			break
	var chest := get_node_or_null(reward_path) as CanvasItem
	if chest == null:
		return
	chest.visible = all_pressed
	var shape := chest.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape != null:
		shape.disabled = not all_pressed
