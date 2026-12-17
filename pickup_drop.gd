class_name PickupDrop
extends Area2D
## A small drop (heart, currency) that bobs on the floor and is collected on
## touch. It applies its item row through Game.collect_item and blinks away if
## left too long. Not a check: drops are never saved.

const PICKUP_SFX := preload("res://assets/audio/sfx/sfx_item_pickup.ogg")

@export var item: ItemData
## Seconds before the drop disappears. 0 keeps it forever.
@export var lifetime: float = 8.0

var _age: float = 0.0
var _taken: bool = false

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if item != null and item.icon != null:
		_sprite.texture = item.icon


func _process(delta: float) -> void:
	_age += delta
	_sprite.position.y = -2.0 + sin(_age * 6.0) * 1.5
	if lifetime <= 0.0:
		return
	if _age > lifetime - 2.0:
		_sprite.visible = int(_age * 10.0) % 2 == 0
	if _age >= lifetime:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if _taken or item == null or not body is Player:
		return
	_taken = true
	Game.collect_item(item, body as Player)
	Game.play_sfx(PICKUP_SFX)
	queue_free()
