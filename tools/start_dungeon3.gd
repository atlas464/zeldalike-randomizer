extends Node
## Test entry into the Dungeon 3 entrance. The overworld link is not built.
##   godot --path . res://tools/start_dungeon3.tscn


func _ready() -> void:
	Game.reset_run()
	Game.current_dungeon_id = "dungeon_3"
	Game.arrival_marker = "FromSouth"
	Game.arrival_facing = Vector2.UP
	get_tree().change_scene_to_file("res://rooms/d3_entrance.tscn")
