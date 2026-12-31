class_name ShortcutGate
extends StaticBody2D
## One-way unlockable shortcut. Solid until the marked side sets its flag.
## Opening from that side is saved for the rest of the run.

@export var flag_id: String = ""
@export var width_tiles: int = 2
@export var height_tiles: int = 1
## When true, walking into this gate from the marked side opens it.
@export var unlock_on_touch: bool = false

var is_open: bool = false

@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D


func _ready() -> void:
	add_to_group("shortcut_gates")
	var atlas := Vector2(16 * maxi(width_tiles, 1), 16 * maxi(height_tiles, 1))
	var size := atlas * 6.0
	var rect := RectangleShape2D.new()
	rect.size = size
	_shape.shape = rect
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(Vector2.ZERO, atlas)
		_sprite.scale = Vector2(6, 6)
	_refresh()


func get_flag_id() -> String:
	return flag_id if flag_id != "" else Game.node_key(self)


func _process(_delta: float) -> void:
	if unlock_on_touch and not is_open:
		for body in _touching_players():
			unlock()
			return
	_refresh()


func unlock() -> void:
	if is_open:
		return
	Game.set_flag(get_flag_id())
	Game.play_sfx(preload("res://assets/audio/sfx/sfx_interact.ogg"))
	_refresh()


func _refresh() -> void:
	var open_now := Game.has_flag(get_flag_id())
	if open_now == is_open and _shape.disabled == open_now:
		return
	is_open = open_now
	_shape.set_deferred("disabled", open_now)
	if _sprite != null:
		_sprite.visible = not open_now


func _touching_players() -> Array:
	var found: Array = []
	var tree := get_tree()
	if tree == null:
		return found
	var scene := tree.current_scene
	if scene == null:
		return found
	var player := scene.get_node_or_null("Player") as Node2D
	if player != null and global_position.distance_to(player.global_position) <= 120.0:
		found.append(player)
	return found
