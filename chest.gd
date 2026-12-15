class_name Chest
extends StaticBody2D
## A chest that holds one item-table entry. Interact from any side, while close,
## to move that entry into the player's item slot. The chest does not know which
## item it holds beyond the resource it was given.

const INTERACT_SFX := preload("res://assets/audio/sfx/sfx_interact.ogg")
const PICKUP_SFX := preload("res://assets/audio/sfx/sfx_item_pickup.ogg")

signal opened(item: ItemData)

@export var item: ItemData

var is_open: bool = false

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	if item != null and Game.has_item(item):
		item = null
		is_open = true
		_sprite.frame = 1


## Called by the player when they interact with this body.
func interact(player: Player) -> void:
	if is_open or item == null or player.item_slot != null:
		return
	var given: ItemData = item
	player.item_slot = given
	Game.equip(given)
	Game.play_sfx(INTERACT_SFX)
	Game.play_sfx(PICKUP_SFX)
	item = null
	is_open = true
	_sprite.frame = 1
	opened.emit(given)
