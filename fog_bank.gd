class_name FogBank
extends StaticBody2D
## Fog bank that blocks a doorway or path until a Galeleaf Fan gust clears it.
## A cleared fog bank stays clear.

const CLEAR_SFX := preload("res://assets/audio/sfx/sfx_interact.ogg")
const TILES := preload("res://art/dungeon3/sunbleached_sky_shrine_tileset.png")

## Saved flag. Empty uses "room scene path#node name".
@export var flag_id: String = ""
@export var width_tiles: int = 2
@export var height_tiles: int = 2

var is_cleared: bool = false
var _frame: float = 0.0

@onready var _art: Sprite2D = $Art
@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	add_to_group("fan_targets")
	add_to_group("fog_banks")
	var size := Vector2(96 * maxi(width_tiles, 1), 96 * maxi(height_tiles, 1))
	var rect := RectangleShape2D.new()
	rect.size = size
	_shape.shape = rect
	if Game.has_flag(get_flag_id()):
		_clear(false)
	else:
		_paint()


func _process(delta: float) -> void:
	if is_cleared:
		return
	_frame += delta
	_paint()


func get_flag_id() -> String:
	return flag_id if flag_id != "" else Game.node_key(self)


func receive_gust(_dir: Vector2, item: ItemData) -> void:
	if is_cleared:
		return
	if item == null or not item.galeleaf_fan:
		return
	clear()


func clear() -> void:
	if is_cleared:
		return
	Game.set_flag(get_flag_id())
	Game.play_sfx(CLEAR_SFX)
	_clear(true)


func _clear(animate: bool) -> void:
	is_cleared = true
	_shape.set_deferred("disabled", true)
	collision_layer = 0
	if _art == null:
		return
	if not animate:
		visible = false
		return
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	tween.tween_callback(hide)


func _paint() -> void:
	if _art == null:
		return
	_art.texture = TILES
	_art.region_enabled = true
	var swirl := int(_frame * 3.0) % 2
	_art.region_rect = Rect2(96, 80, 16, 16) if swirl == 1 else Rect2(80, 80, 16, 16)
	_art.scale = Vector2(float(maxi(width_tiles, 1)) * 6.0, float(maxi(height_tiles, 1)) * 6.0)
