class_name GustBlock
extends StaticBody2D
## Heavy block wedged in a doorway. The hero cannot walk-push it. Only a
## Galeleaf Fan gust from the loft side blows it into the far room, clearing
## the doorway both ways.

const TILES_PROPS := preload("res://art/dungeon3/sunbleached_sky_shrine_props.png")
const BLOW_SFX := preload("res://assets/audio/sfx/sfx_interact.ogg")

## Saved flag. Empty uses "room scene path#node name".
@export var flag_id: String = ""
## Direction the gust must be travelling (compared with the gust's travel
## direction, not the side it starts from), so LEFT accepts a gust blowing
## left. Zero accepts any gust.
@export var required_from: Vector2 = Vector2.LEFT
## Where the block sits after it is blown clear.
@export var cleared_position: Vector2 = Vector2(288, 540)

var is_cleared: bool = false

@onready var _art: Sprite2D = $Art
@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	add_to_group("fan_targets")
	add_to_group("gust_blocks")
	_paint()
	if Game.has_flag(get_flag_id()):
		_apply_cleared()


func get_flag_id() -> String:
	return flag_id if flag_id != "" else Game.node_key(self)


func receive_gust(dir: Vector2, item: ItemData) -> void:
	if is_cleared:
		return
	if item == null or not item.galeleaf_fan:
		return
	if required_from != Vector2.ZERO and dir.dot(required_from) < 0.5:
		return
	clear()


func clear() -> void:
	if is_cleared:
		return
	Game.set_flag(get_flag_id())
	Game.play_sfx(BLOW_SFX)
	_apply_cleared()


func _apply_cleared() -> void:
	is_cleared = true
	global_position = cleared_position
	_shape.set_deferred("disabled", true)
	collision_layer = 0


func _paint() -> void:
	if _art == null:
		return
	_art.texture = TILES_PROPS
	_art.region_enabled = true
	_art.region_rect = Rect2(112, 32, 16, 16)
