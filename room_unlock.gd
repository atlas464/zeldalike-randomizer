extends Node
## Sets a saved flag when this room is entered, used to open a one-way
## shortcut from the marked side.

@export var flag_id: String = ""


func _ready() -> void:
	if flag_id != "":
		Game.set_flag(flag_id)
