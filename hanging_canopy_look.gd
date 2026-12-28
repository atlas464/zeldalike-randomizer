class_name HangingCanopyLook
extends RefCounted
## Draws Hanging Canopy floor, wall, gap, and prop art over a Dungeon 2 room.
## Collision, gates, checks, and object positions stay on the existing nodes.

const TILESET := preload("res://art/dungeon2/hanging_canopy_tileset.tres")
const TILES := preload("res://art/dungeon2/hanging_canopy_tileset.png")
const PROPS := preload("res://art/dungeon2/hanging_canopy_props.png")

const FLOOR_CELLS: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
]


static func apply(room: Node2D) -> void:
	_paint_floor(room)
	_paint_walls(room)
	_paint_gaps(room)
	_restyle_props(room)
	_place_decor(room)


static func _paint_floor(room: Node2D) -> void:
	var floor_rect := room.get_node_or_null("Floor") as CanvasItem
	if floor_rect != null:
		floor_rect.visible = false
	var layer := TileMapLayer.new()
	layer.name = "CanopyFloor"
	layer.tile_set = TILESET
	layer.z_index = -2
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	room.add_child(layer)
	room.move_child(layer, 0)
	for y in range(0, 180, 16):
		for x in range(0, 320, 16):
			var pick := FLOOR_CELLS[(x / 16 + y / 16 * 3) % FLOOR_CELLS.size()]
			layer.set_cell(Vector2i(x / 16, y / 16), 0, pick)


static func _paint_walls(room: Node2D) -> void:
	var holder := Node2D.new()
	holder.name = "CanopyWalls"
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
		_fill_wall(holder, top_left, size, Vector2i(1, 1))


static func _fill_wall(holder: Node2D, top_left: Vector2, size: Vector2, cell: Vector2i) -> void:
	var y := 0.0
	while y < size.y:
		var h := minf(16.0, size.y - y)
		var x := 0.0
		while x < size.x:
			var w := minf(16.0, size.x - x)
			_stamp(holder, TILES, cell, top_left + Vector2(x, y), Vector2(w, h))
			x += 16.0
		y += 16.0


static func _paint_gaps(room: Node2D) -> void:
	var holder := Node2D.new()
	holder.name = "CanopyGaps"
	holder.z_index = -1
	room.add_child(holder)
	for child in room.get_children():
		var gap := child as ThornGap
		if gap == null:
			continue
		var origin := gap.position - gap.size * 0.5
		var y := 0.0
		while y < gap.size.y:
			var x := 0.0
			while x < gap.size.x:
				var cell := Vector2i(0, 3)
				if y + 16.0 >= gap.size.y:
					cell = Vector2i(1, 4)
				_stamp(holder, TILES, cell, origin + Vector2(x, y), Vector2(16, 16))
				x += 16.0
			y += 16.0


static func _restyle_props(room: Node2D) -> void:
	for child in room.get_children():
		if child is Chest:
			var sprite := child.get_node_or_null("Sprite2D") as Sprite2D
			if sprite != null:
				sprite.texture = PROPS
				sprite.region_enabled = true
				sprite.region_rect = Rect2(0, 32, 16, 16)
				sprite.hframes = 1
		elif child is BreakablePod:
			var pod := child.get_node_or_null("Sprite2D") as Sprite2D
			if pod != null:
				pod.texture = PROPS
				pod.region_enabled = true
				pod.region_rect = Rect2(96, 16, 16, 16)
				pod.hframes = 1
		elif child is VineCurtain:
			var vine := child.get_node_or_null("Sprite2D") as Sprite2D
			if vine != null:
				vine.texture = PROPS
				vine.region_enabled = true
				vine.region_rect = Rect2(16, 0, 16, 32)
		elif child is Door:
			var door := child as Door
			var sprite := door.get_node_or_null("Sprite2D") as Sprite2D
			if sprite == null or not door.show_sprite:
				continue
			sprite.texture = TILES
			sprite.region_enabled = true
			sprite.hframes = 1
			if door.required_item != null:
				sprite.region_rect = Rect2(48, 32, 16, 16)
			elif door.requires_small_key:
				sprite.region_rect = Rect2(32, 32, 16, 16)
			else:
				sprite.region_rect = Rect2(16, 32, 16, 16)


static func _place_decor(room: Node2D) -> void:
	var holder := Node2D.new()
	holder.name = "CanopyDecor"
	room.add_child(holder)
	for spot in _decor_for(str(room.get("room_id"))):
		var sprite := Sprite2D.new()
		sprite.texture = PROPS if spot.get("props", false) else TILES
		sprite.region_enabled = true
		sprite.region_rect = spot["rect"]
		sprite.centered = false
		sprite.position = spot["pos"]
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		holder.add_child(sprite)


static func _decor_for(room_id: String) -> Array:
	match room_id:
		"d2_entrance":
			return [
				_prop(Rect2(32, 0, 32, 32), Vector2(144, 132), true),
				_prop(Rect2(16, 0, 16, 32), Vector2(40, 28), true),
				_prop(Rect2(16, 0, 16, 32), Vector2(264, 28), true),
				_prop(Rect2(96, 0, 16, 16), Vector2(48, 120), true),
				_prop(Rect2(96, 0, 16, 16), Vector2(256, 120), true),
			]
		"d2_canopy_hub":
			return [
				_prop(Rect2(112, 0, 16, 16), Vector2(148, 36), true),
				_prop(Rect2(96, 0, 16, 16), Vector2(40, 128), true),
			]
		"d2_miniboss":
			return [
				_prop(Rect2(16, 0, 16, 32), Vector2(36, 28), true),
				_prop(Rect2(16, 0, 16, 32), Vector2(268, 28), true),
			]
		"d2_boss_room":
			return [
				_prop(Rect2(112, 0, 16, 16), Vector2(40, 36), true),
				_prop(Rect2(112, 0, 16, 16), Vector2(264, 36), true),
				_prop(Rect2(0, 48, 16, 16), Vector2(80, 140), true),
				_prop(Rect2(0, 48, 16, 16), Vector2(224, 140), true),
			]
		"d2_boss_antechamber":
			return [
				_prop(Rect2(48, 32, 16, 16), Vector2(40, 36), true),
				_prop(Rect2(48, 32, 16, 16), Vector2(264, 36), true),
			]
		_:
			return [
				_prop(Rect2(96, 0, 16, 16), Vector2(36, 132), true),
			]


static func _prop(rect: Rect2, pos: Vector2, props: bool) -> Dictionary:
	return {"rect": rect, "pos": pos, "props": props}


static func _stamp(holder: Node2D, atlas: Texture2D, cell: Vector2i, pos: Vector2, size: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = atlas
	sprite.region_enabled = true
	sprite.region_rect = Rect2(cell.x * 16, cell.y * 16, size.x, size.y)
	sprite.centered = false
	sprite.position = pos
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	holder.add_child(sprite)
