class_name WindBridge
extends Node2D
## Wind bridge in the Boss Antechamber. Starts turned aside and turns into
## place when the Gale Switch is spun. The turned state stays.

@export var gap_path: NodePath
@export var block_path: NodePath

const TILES := preload("res://art/dungeon3/sunbleached_sky_shrine_tileset.png")

@onready var _art: Sprite2D = $Art


func _ready() -> void:
	add_to_group("wind_bridges")
	refresh()


func refresh() -> void:
	var turned := Game.gale_switch_spun
	var gap := get_node_or_null(gap_path) as CanvasItem
	if gap != null:
		gap.visible = not turned
		if gap is CollisionObject2D:
			(gap as CollisionObject2D).set_deferred("collision_layer", 0 if turned else 1)
	var block := get_node_or_null(block_path) as CollisionShape2D
	if block != null:
		block.set_deferred("disabled", turned)
	if _art != null:
		_art.texture = TILES
		_art.region_enabled = true
		_art.region_rect = Rect2(48, 96, 16, 16) if turned else Rect2(16, 96, 16, 16)
		_art.visible = true
