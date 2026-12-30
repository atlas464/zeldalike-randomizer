class_name WindSeal
extends StaticBody2D
## Wind seal in the Boss Antechamber. Starts closed and opens when the Vane
## Wheel is spun. The open state stays.

const TILES := preload("res://art/dungeon3/sunbleached_sky_shrine_tileset.png")

@onready var _art: Sprite2D = $Art
@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	add_to_group("wind_seals")
	refresh()


func refresh() -> void:
	var open := Game.vane_wheel_spun
	_shape.set_deferred("disabled", open)
	collision_layer = 0 if open else 1
	if _art != null:
		_art.texture = TILES
		_art.region_enabled = true
		_art.region_rect = Rect2(96, 96, 16, 16) if open else Rect2(80, 96, 16, 16)
