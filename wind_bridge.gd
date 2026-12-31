class_name WindBridge
extends Node2D
## Wind bridge in the Boss Antechamber. Starts turned aside and turns into
## place when the Gale Switch is spun. The turned state stays.
##
## Not placed in any room yet: the rebuilt D3 does not use it, but
## docs/DUNGEON_3.md still plans wind bridges (R02, R12, the 2F Sanctum).
## Kept for that work; tests/test_wind_mechanics.gd spawns it directly.

@export var gap_path: NodePath
@export var block_path: NodePath

const TILES := preload("res://art/dungeon3/sunbleached_sky_shrine_tileset.png")

@onready var _art: Sprite2D = $Art


func _ready() -> void:
	add_to_group("wind_bridges")
	refresh()


func refresh() -> void:
	var turned := Game.vane_wheel_spun
	var gap := get_node_or_null(gap_path) as CanvasItem
	if gap != null:
		gap.visible = not turned
		if gap is CollisionObject2D:
			(gap as CollisionObject2D).set_deferred("collision_layer", 0 if turned else 1)
	var block := get_node_or_null(block_path) as CollisionShape2D
	if block != null:
		block.set_deferred("disabled", turned)
	if _art != null:
		_art.texture = TILES
		_art.region_enabled = true
		_art.region_rect = Rect2(48, 96, 16, 16) if turned else Rect2(16, 96, 16, 16)
		_art.visible = true
		if block != null and block.shape is RectangleShape2D:
			var size := (block.shape as RectangleShape2D).size
			_art.visible = false
			var holder := get_node_or_null("Span") as Node2D
			if holder == null:
				holder = Node2D.new()
				holder.name = "Span"
				add_child(holder)
			else:
				for child in holder.get_children():
					holder.remove_child(child)
					child.queue_free()
			var x := -size.x * 0.5
			while x < size.x * 0.5:
				var w := minf(96.0, size.x * 0.5 - x)
				var tile := Sprite2D.new()
				tile.texture = TILES
				tile.region_enabled = true
				tile.region_rect = Rect2(_art.region_rect.position, Vector2(w / 6.0, size.y / 6.0))
				tile.centered = false
				tile.position = Vector2(x, -size.y * 0.5)
				tile.scale = Vector2(6, 6)
				tile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				holder.add_child(tile)
				x += w
