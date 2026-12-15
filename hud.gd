extends CanvasLayer
## Shows the equipped item's icon. Updates when the slot changes.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Game.equipment_changed.connect(_refresh)
	_refresh()


func _refresh(_item: ItemData = null) -> void:
	var item := Game.equipped_item()
	var show := item != null and item.icon != null
	$Frame.visible = show
	$Icon.visible = show
	if show:
		$Icon.texture = item.icon
