class_name EmberCryptLook
extends RefCounted
## Draws Ember Crypt floor, wall, and prop art over a Dungeon 1 room.
## Collision, gates, checks, and object positions stay on the existing nodes.

const TILESET := preload("res://art/dungeon1/ember_crypt_tileset.tres")
const TILES := preload("res://art/dungeon1/ember_crypt_tileset.png")
const PROPS := preload("res://art/dungeon1/ember_crypt_props.png")
const CHEST := preload("res://art/dungeon1/chest.png")
const BRAZIER := preload("res://art/dungeon1/brazier.png")
const URN := preload("res://art/dungeon1/urn.png")
const DOOR := preload("res://art/dungeon1/door.png")
const DOOR_LOCKED := preload("res://art/dungeon1/door_locked.png")
const DOOR_BOSS := preload("res://art/dungeon1/door_boss.png")
const VINE := preload("res://art/dungeon1/vine_curtain.png")

const FLOOR_CELLS: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0),
]


static func apply(room: Node2D) -> void:
	_paint_floor(room)
	_paint_walls(room)
	_restyle_props(room)
	_place_decor(room)


static func _paint_floor(room: Node2D) -> void:
	var floor_rect := room.get_node_or_null("Floor") as CanvasItem
	if floor_rect != null:
		floor_rect.visible = false
	var layer := TileMapLayer.new()
	layer.name = "CryptFloor"
	layer.tile_set = TILESET
	layer.z_index = -2
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	room.add_child(layer)
	room.move_child(layer, 0)
	# Room is 1920x1080. South wall starts at y=984, so the last floor row is partial.
	for y in range(0, 1080, 96):
		for x in range(0, 1920, 96):
			var pick := FLOOR_CELLS[(x / 96 + y / 96 * 3) % FLOOR_CELLS.size()]
			layer.set_cell(Vector2i(x / 96, y / 96), 0, pick)
	if str(room.get("room_id")) == "d1_entrance":
		layer.set_cell(Vector2i(9, 5), 0, Vector2i(5, 0))
		layer.set_cell(Vector2i(10, 5), 0, Vector2i(6, 0))
		layer.set_cell(Vector2i(9, 6), 0, Vector2i(5, 1))
		layer.set_cell(Vector2i(10, 6), 0, Vector2i(6, 1))


static func _paint_walls(room: Node2D) -> void:
	var holder := Node2D.new()
	holder.name = "CryptWalls"
	holder.z_index = -1
	room.add_child(holder)
	for child in room.get_children():
		var body := child as StaticBody2D
		if body == null:
			continue
		var sprite := body.get_node_or_null("Sprite") as CanvasItem
		if sprite == null:
			continue
		sprite.visible = false
		var shape_node := body.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if shape_node == null or not (shape_node.shape is RectangleShape2D):
			continue
		var size := (shape_node.shape as RectangleShape2D).size
		var top_left := body.position + shape_node.position - size * 0.5
		_fill_wall(holder, top_left, size, _wall_cell(body.name, top_left, size))


static func _wall_cell(node_name: String, top_left: Vector2, size: Vector2) -> Vector2i:
	if node_name.begins_with("WallNorth") or top_left.y <= 0.0 and size.y <= 96.0:
		return Vector2i(1, 1)
	if node_name.begins_with("WallSouth") or top_left.y >= 984.0:
		return Vector2i(2, 1)
	if node_name.begins_with("WallWest") or top_left.x <= 0.0 and size.x <= 96.0:
		return Vector2i(3, 1)
	if node_name.begins_with("WallEast") or top_left.x >= 1824.0:
		return Vector2i(4, 1)
	return Vector2i(0, 1)


static func _fill_wall(holder: Node2D, top_left: Vector2, size: Vector2, cell: Vector2i) -> void:
	var y := 0.0
	while y < size.y:
		var h := minf(96.0, size.y - y)
		var x := 0.0
		while x < size.x:
			var w := minf(96.0, size.x - x)
			_stamp(holder, TILES, cell, top_left + Vector2(x, y), Vector2(w, h))
			x += 96.0
		y += 96.0


static func _restyle_props(room: Node2D) -> void:
	for child in room.get_children():
		if child is Chest:
			_sheet(child.get_node_or_null("Sprite2D"), CHEST, 2)
		elif child is Brazier:
			_sheet(child.get_node_or_null("Sprite2D"), BRAZIER, 3)
		elif child is BreakablePod:
			_sheet(child.get_node_or_null("Sprite2D"), URN, 2)
		elif child is VineCurtain or child is LitGate:
			var vine := child.get_node_or_null("Sprite2D") as Sprite2D
			if vine != null:
				vine.texture = VINE
				vine.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		elif child is Door:
			var door := child as Door
			var sprite := door.get_node_or_null("Sprite2D") as Sprite2D
			if sprite == null:
				continue
			if door.required_item != null:
				sprite.texture = DOOR_BOSS
			elif door.requires_small_key:
				sprite.texture = DOOR_LOCKED
			else:
				sprite.texture = DOOR
			sprite.hframes = 2


static func _sheet(sprite: Sprite2D, texture: Texture2D, frames: int) -> void:
	if sprite == null:
		return
	sprite.texture = texture
	sprite.hframes = frames
	sprite.vframes = 1


static func _place_decor(room: Node2D) -> void:
	var holder := Node2D.new()
	holder.name = "CryptDecor"
	room.add_child(holder)
	var spots: Array = _decor_for(str(room.get("room_id")))
	for spot in spots:
		var sprite := Sprite2D.new()
		sprite.texture = PROPS
		sprite.region_enabled = true
		sprite.region_rect = spot["rect"]
		sprite.centered = false
		sprite.position = spot["pos"]
		sprite.scale = Vector2(6, 6)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		holder.add_child(sprite)


static func _decor_for(room_id: String) -> Array:
	match room_id:
		"d1_entrance":
			return [
				_prop(Rect2(0, 16, 16, 32), Vector2(216, 672)),
				_prop(Rect2(0, 16, 16, 32), Vector2(1608, 672)),
				_prop(Rect2(16, 16, 16, 32), Vector2(216, 168)),
				_prop(Rect2(16, 16, 16, 32), Vector2(1608, 168)),
			]
		"d1_west_brazier":
			return [
				_prop(Rect2(16, 16, 16, 32), Vector2(168, 168)),
				_prop(Rect2(16, 16, 16, 32), Vector2(1656, 168)),
			]
		"d1_west_key":
			return [
				_prop(Rect2(112, 0, 16, 16), Vector2(240, 216)),
				_prop(Rect2(112, 16, 16, 16), Vector2(240, 768)),
			]
		"d1_sw_alcove":
			return [
				_prop(Rect2(32, 16, 32, 16), Vector2(1200, 216)),
			]
		"d1_central_hub":
			return [
				_prop(Rect2(16, 16, 16, 32), Vector2(168, 168)),
				_prop(Rect2(16, 16, 16, 32), Vector2(1656, 168)),
			]
		"d1_item_vault":
			return [
				_prop(Rect2(48, 0, 16, 16), Vector2(1200, 216)),
			]
		"d1_east_entry":
			return [
				_prop(Rect2(112, 0, 16, 16), Vector2(168, 168)),
				_prop(Rect2(112, 0, 16, 16), Vector2(1656, 816)),
			]
		"d1_miniboss":
			return [
				_prop(Rect2(112, 0, 16, 16), Vector2(168, 168)),
				_prop(Rect2(112, 0, 16, 16), Vector2(1656, 168)),
				_prop(Rect2(64, 32, 16, 16), Vector2(168, 840)),
				_prop(Rect2(64, 32, 16, 16), Vector2(1656, 840)),
			]
		"d1_se_vault":
			return [
				_prop(Rect2(32, 16, 32, 16), Vector2(1200, 216)),
				_prop(Rect2(112, 16, 16, 16), Vector2(288, 768)),
			]
		"d1_east_channel":
			return [
				_prop(Rect2(16, 16, 16, 32), Vector2(168, 168)),
				_prop(Rect2(16, 16, 16, 32), Vector2(1656, 168)),
				_prop(Rect2(16, 16, 16, 32), Vector2(168, 720)),
				_prop(Rect2(16, 16, 16, 32), Vector2(1656, 720)),
			]
		"d1_boss_key":
			return [
				_prop(Rect2(0, 16, 16, 32), Vector2(1680, 672)),
			]
		"d1_boss_antechamber":
			return [
				_prop(Rect2(112, 0, 16, 16), Vector2(168, 168)),
				_prop(Rect2(112, 0, 16, 16), Vector2(168, 816)),
			]
		"d1_boss_room":
			return [
				_prop(Rect2(112, 16, 16, 16), Vector2(240, 240)),
				_prop(Rect2(112, 16, 16, 16), Vector2(1584, 240)),
				_prop(Rect2(64, 32, 16, 16), Vector2(240, 840)),
				_prop(Rect2(64, 32, 16, 16), Vector2(1584, 840)),
			]
		_:
			return []


static func _prop(rect: Rect2, pos: Vector2) -> Dictionary:
	return {"rect": rect, "pos": pos}


static func _stamp(holder: Node2D, atlas: Texture2D, cell: Vector2i, pos: Vector2, size: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = atlas
	sprite.region_enabled = true
	sprite.region_rect = Rect2(cell.x * 16, cell.y * 16, size.x / 6.0, size.y / 6.0)
	sprite.centered = false
	sprite.position = pos
	sprite.scale = Vector2(6, 6)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	holder.add_child(sprite)
