class_name LitGate
extends StaticBody2D
## Solid until every linked brazier is lit at the same time. Then it opens
## and stays open for the run. A fire shot does not open it: there is no ignite().

signal opened

@export var braziers: Array[NodePath] = []
## Saved flag id. Empty uses "room scene path#node name".
@export var flag_id: String = ""
@export var width_tiles: int = 2
@export var height_tiles: int = 1

var is_open: bool = false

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
		_open_gate(false)
		return
	for path in braziers:
		var brazier := get_node_or_null(path) as Brazier
		if brazier != null and not brazier.lit_changed.is_connected(_on_lit):
			brazier.lit_changed.connect(_on_lit)
	_on_lit(false)


func get_flag_id() -> String:
	return flag_id if flag_id != "" else Game.node_key(self)


func _on_lit(_is_lit: bool) -> void:
	if is_open:
		return
	for path in braziers:
		var brazier := get_node_or_null(path) as Brazier
		if brazier == null or not brazier.is_lit:
			return
	Game.set_flag(get_flag_id())
	_open_gate(true)


func _open_gate(animate: bool) -> void:
	is_open = true
	_shape.set_deferred("disabled", true)
	opened.emit()
	if not animate:
		visible = false
		return
	var t := create_tween()
	t.tween_property(_sprite, "modulate", Color(1.0, 0.7, 0.3), 0.12)
	t.tween_property(_sprite, "modulate", Color(0.4, 0.15, 0.05, 0.0), 0.35)
	t.tween_callback(hide)
