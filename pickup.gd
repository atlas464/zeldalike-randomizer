class_name ItemPickup
extends Area2D
## Adds an item-table entry to the collected set without replacing the equipped slot.

const PICKUP_SFX := preload("res://assets/audio/sfx/sfx_item_pickup.ogg")

@export var item: ItemData
@export var starts_hidden: bool = false

@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if item != null and Game.has_item(item):
		queue_free()
		return
	var show := not starts_hidden or Game.switch_smashed
	_set_available(show)


func reveal() -> void:
	_set_available(true)
	for body in get_overlapping_bodies():
		_on_body_entered(body)


func _set_available(on: bool) -> void:
	visible = on
	monitoring = on
	_shape.set_deferred("disabled", not on)


func _on_body_entered(body: Node) -> void:
	if not visible or item == null or not body is Player:
		return
	Game.collect(item)
	Game.play_sfx(PICKUP_SFX)
	queue_free()
