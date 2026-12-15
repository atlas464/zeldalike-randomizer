class_name Door
extends StaticBody2D
## A walk-through doorway. If required_item is set, the doorway stays blocked
## until that item-table entry has been collected. The door never checks names.

## Path, not a PackedScene, so rooms can link to each other without a load cycle
## that leaves the return door's target empty.
@export_file("*.tscn") var target_scene_path: String = ""
@export var arrival_marker: String = ""
@export var arrival_facing: Vector2 = Vector2.ZERO
@export var required_item: ItemData
@export var show_sprite: bool = true

var _open: bool = true
var _busy: bool = false

@onready var _block: CollisionShape2D = $Block
@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	if _sprite != null:
		_sprite.visible = show_sprite
	_apply_lock(Game.has_item(required_item))


func _process(_delta: float) -> void:
	if required_item == null or _busy:
		return
	var open_now := Game.has_item(required_item)
	if open_now != _open:
		_apply_lock(open_now)


func _apply_lock(open_now: bool) -> void:
	_open = open_now
	_block.set_deferred("disabled", open_now)
	if _sprite != null and _sprite.visible:
		_sprite.frame = 1 if open_now else 0


func _on_sense_body_entered(body: Node) -> void:
	if _busy or target_scene_path == "" or not body is Player:
		return
	if not Game.has_item(required_item):
		return
	_busy = true
	Game.remember_equipment(body)
	Game.arrival_marker = arrival_marker
	Game.arrival_facing = arrival_facing
	get_tree().call_deferred("change_scene_to_file", target_scene_path)
