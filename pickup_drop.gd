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
	_sprite.position.y = -12.0 + sin(_age * 6.0) * 9.0
	if lifetime <= 0.0:
		return
	if _age > lifetime - 2.0:
		_sprite.visible = int(_age * 10.0) % 2 == 0
	if _age >= lifetime:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if body is Player:
		_collect(body as Player)


## A fire shot thaws the crystal and grants whatever it was holding.
func ignite() -> void:
	_collect(null)


func take_damage(_amount: int, _from_dir: Vector2 = Vector2.ZERO, _source: ItemData = null) -> void:
	_collect(null)


func _collect(player: Player) -> void:
	if _taken or item == null:
		return
	_taken = true
	Game.collect_item(item, player)
	Game.play_sfx(PICKUP_SFX)
	queue_free()
