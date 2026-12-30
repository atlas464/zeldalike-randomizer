class_name LightBlock
extends AnimatableBody2D
## Light stone block. Slides one tile per push from a gust or from the hero
## walking into it. Stops against walls, plates, or other blocks. Can always
## be pushed back, so a block never strands the player.

const TILE := 16.0
const PROPS := preload("res://art/dungeon3/sunbleached_sky_shrine_props.png")

var _busy: bool = false

@onready var _art: Sprite2D = $Art


func _ready() -> void:
	add_to_group("light_blocks")
	sync_to_physics = false
	_paint()


func receive_gust(dir: Vector2, item: ItemData) -> void:
	if item == null or not item.galeleaf_fan:
		return
	try_push(_cardinal(dir))


func try_push(dir: Vector2) -> bool:
	if _busy or dir == Vector2.ZERO:
		return false
	var dest := global_position + dir * TILE
	if not _can_occupy(dest):
		return false
	_busy = true
	global_position = dest
	_busy = false
	get_tree().call_group("floor_plates", "refresh")
	return true


func _physics_process(_delta: float) -> void:
	var player := _player()
	if player == null or _busy:
		return
	var offset := global_position - player.global_position
	if offset.length() > 14.0:
		return
	if player.move_input == Vector2.ZERO:
		return
	var push := _cardinal(player.move_input)
	if push == Vector2.ZERO:
		return
	if offset.dot(push) < 4.0:
		return
	try_push(push)


func _can_occupy(dest: Vector2) -> bool:
	if dest.x < 24.0 or dest.x > 296.0 or dest.y < 24.0 or dest.y > 156.0:
		return false
	var space := get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(14, 14)
	query.shape = shape
	query.transform = Transform2D(0.0, dest)
	query.collision_mask = 1
	query.exclude = [get_rid()]
	var hits := space.intersect_shape(query, 8)
	for hit in hits:
		var collider: Object = hit.get("collider")
		if collider == self:
			continue
		if collider is Player:
			continue
		if collider is FloorPlate:
			continue
		return false
	for node in get_tree().get_nodes_in_group("light_blocks"):
		if node == self:
			continue
		var other := node as Node2D
		if other != null and other.global_position.distance_to(dest) < 12.0:
			return false
	return true


func _cardinal(dir: Vector2) -> Vector2:
	if absf(dir.x) > absf(dir.y):
		return Vector2.RIGHT if dir.x > 0.0 else Vector2.LEFT
	if dir.y != 0.0:
		return Vector2.DOWN if dir.y > 0.0 else Vector2.UP
	return Vector2.ZERO


func _paint() -> void:
	if _art == null:
		return
	_art.texture = PROPS
	_art.region_enabled = true
	_art.region_rect = Rect2(64, 32, 16, 16)


func _player() -> Player:
	var scene := get_tree().current_scene if get_tree() != null else null
	if scene == null:
		return null
	return scene.get_node_or_null("Player") as Player
