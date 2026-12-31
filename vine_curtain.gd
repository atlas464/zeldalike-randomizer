class_name VineCurtain
extends StaticBody2D
## A solid curtain of vines that burns away when ignite() is called by a fire
## shot. The burned state is saved as a room flag, so it stays cleared after
## the hero leaves and comes back. Sword hits do nothing.

const BURN_SFX := preload("res://assets/audio/sfx/sfx_fire_burst.wav")

signal burned

## Saved flag id. Empty uses "room scene path#node name".
@export var flag_id: String = ""
## Size in 96-pixel tiles. Door gaps are 2 tiles wide.
@export var width_tiles: int = 2
@export var height_tiles: int = 1

var is_burned: bool = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	var atlas := Vector2(16 * maxi(width_tiles, 1), 16 * maxi(height_tiles, 1))
	var size := atlas * 6.0
	var rect := RectangleShape2D.new()
	rect.size = size
	_shape.shape = rect
	_sprite.region_enabled = true
	_sprite.region_rect = Rect2(Vector2.ZERO, atlas)
	_sprite.scale = Vector2(6, 6)
	if Game.has_flag(get_flag_id()):
		_clear(false)


func get_flag_id() -> String:
	return flag_id if flag_id != "" else Game.node_key(self)


## Burns the curtain away for the rest of the run.
func ignite() -> void:
	if is_burned:
		return
	Game.set_flag(get_flag_id())
	Game.play_sfx(BURN_SFX)
	_clear(true)


func _clear(animate: bool) -> void:
	is_burned = true
	_shape.set_deferred("disabled", true)
	burned.emit()
	if not animate:
		visible = false
		return
	var t := create_tween()
	t.tween_property(_sprite, "modulate", Color(1.0, 0.55, 0.2), 0.12)
	t.tween_property(_sprite, "modulate", Color(0.3, 0.1, 0.05, 0.0), 0.35)
	t.tween_callback(hide)
