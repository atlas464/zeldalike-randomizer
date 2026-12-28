class_name Chest
extends StaticBody2D
## A chest that holds one item-table entry. Interact from any side, while close,
## to collect it. Opened state is saved by chest_id, not by item, so chests can
## hold duplicates (small keys, currency) and open while the slot is full.
## Contents come from the placement table by check ID; the exported item is the
## fallback when the table has no entry. What the entry does on pickup is
## decided by its data in Game.collect_item().

const INTERACT_SFX := preload("res://assets/audio/sfx/sfx_interact.ogg")
const PICKUP_SFX := preload("res://assets/audio/sfx/sfx_item_pickup.ogg")

signal opened(item: ItemData)

## Fallback contents when the placement table has no entry for this check.
@export var item: ItemData
## Saved check id, such as "d1_guard_key1". Empty uses "room scene path#node name".
@export var chest_id: String = ""

var is_open: bool = false

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	item = Game.placed_item(get_chest_id(), item)
	if Game.is_chest_opened(get_chest_id()):
		_show_open()


## The id this chest saves its opened state under.
func get_chest_id() -> String:
	return chest_id if chest_id != "" else Game.node_key(self)


## Called by the player when they interact with this body.
func interact(player: Player) -> void:
	if is_open or item == null:
		return
	var given: ItemData = item
	Game.mark_chest_opened(get_chest_id())
	_show_open()
	Game.play_sfx(INTERACT_SFX)
	Game.play_sfx(PICKUP_SFX)
	Game.collect_item(given, player)
	_show_received(given)
	opened.emit(given)


## Names the pickup in the overlay text box. Already-open chests skip this
## because interact() returns before collect.
func _show_received(given: ItemData) -> void:
	var overlay := get_node_or_null("/root/HeldItemOverlay")
	if overlay != null and overlay.has_method("show_received"):
		overlay.show_received(given)


func _show_open() -> void:
	item = null
	is_open = true
	_sprite.frame = 1
