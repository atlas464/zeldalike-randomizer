class_name GustLane
extends Area2D
## Floor strip with a steady wind. Pushes the hero slowly along it and deals
## no damage. Never pushes the hero off a ledge or into a pit, and never
## blocks the way back.

@export var push_dir: Vector2 = Vector2.RIGHT
@export var push_speed: float = 168.0
@export var size: Vector2 = Vector2(384, 96)

const TILES := preload("res://art/dungeon3/sunbleached_sky_shrine_tileset.png")

@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _art: Sprite2D = $Art


func _ready() -> void:
	add_to_group("gust_lanes")
	collision_layer = 0
	collision_mask = 2
	var rect := RectangleShape2D.new()
	rect.size = size
	_shape.shape = rect
	_paint()


func _physics_process(delta: float) -> void:
	for body in get_overlapping_bodies():
		var player := body as Player
		if player == null:
			continue
		var dir := push_dir.normalized()
		var next := player.global_position + dir * push_speed * delta
		if next.x < 120.0 or next.x > 1800.0 or next.y < 120.0 or next.y > 960.0:
			continue
		player.global_position = next


func _paint() -> void:
	if _art == null:
		return
	_art.texture = TILES
	_art.region_enabled = true
	var horizontal := absf(push_dir.x) >= absf(push_dir.y)
	_art.region_rect = Rect2(48, 80, 16, 16) if horizontal else Rect2(64, 80, 16, 16)
	_art.scale = Vector2(size.x / 16.0, size.y / 16.0)
	if horizontal and push_dir.x < 0.0:
		_art.flip_h = true
	if not horizontal and push_dir.y < 0.0:
		_art.flip_v = true
