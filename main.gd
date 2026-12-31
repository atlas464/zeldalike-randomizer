extends Node2D
## Old combat sandbox. Upscales the tiled placeholder floor and walls to the 96 px world.


func _ready() -> void:
	PlaceholderTiles.apply(self)
