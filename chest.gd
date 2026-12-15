class_name Chest
extends StaticBody2D
## A chest that holds one item-table entry. Interact while facing it to move
## that entry into the player's item slot. The chest does not know which item
## it holds beyond the resource it was given.

signal opened(item: ItemData)

@export var item: ItemData

var is_open: bool = false

@onready var _sprite: Sprite2D = $Sprite2D


## Called by the player when they interact with this body.
func interact(player: Player) -> void:
	if is_open or item == null or player.item_slot != null:
		return
	var given: ItemData = item
	player.item_slot = given
	item = null
	is_open = true
	_sprite.frame = 1
	opened.emit(given)
