extends Node
## Headless check that the vanilla placement table matches Dungeon 1 chests.
## Run:
##   godot --headless --path . res://tools/verify_vanilla_placements.tscn


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var problems := PlacementVerify.vanilla_mismatches()
	problems.append_array(PlacementVerify.runtime_mismatches())
	get_tree().quit(PlacementVerify.report(problems))
