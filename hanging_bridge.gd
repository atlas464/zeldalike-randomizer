class_name HangingBridge
extends Node2D
## Hanging bridge over a gap. Starts raised, then lowers when the
## Counterweight Switch is pulled. The lowered state stays.

@export var gap_path: NodePath
@export var block_path: NodePath

@onready var _art: Sprite2D = $Art


func _ready() -> void:
	add_to_group("hanging_bridges")
	refresh()


func refresh() -> void:
	var raised := Game.canopy_switch_pulled
	var gap := get_node_or_null(gap_path) as ThornGap
	if gap != null:
		gap.monitoring = not raised
		gap.set_deferred("monitorable", false)
		var shape := gap.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if shape != null:
			shape.set_deferred("disabled", raised)
	var block := get_node_or_null(block_path) as CollisionShape2D
	if block != null:
		block.set_deferred("disabled", raised)
	if _art != null:
		_art.visible = raised
