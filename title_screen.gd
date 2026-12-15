extends Control
## Boot screen. Start loads the overworld. Title music is started by Game.

var _started: bool = false


func _ready() -> void:
	$Start.pressed.connect(_start)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
		_start()
		get_viewport().set_input_as_handled()


func _start() -> void:
	if _started:
		return
	_started = true
	get_tree().change_scene_to_file("res://overworld.tscn")
