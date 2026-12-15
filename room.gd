extends Node2D
## Puts the hero on the doorway they arrived through and restores the equipped item.


func _ready() -> void:
	var player := get_node_or_null("Player") as Player
	if player == null:
		return
	player.item_slot = Game.equipped_item()
	if Game.arrival_marker == "":
		return
	var marker := get_node_or_null(Game.arrival_marker) as Node2D
	if marker != null:
		player.arrive(marker.position, Game.arrival_facing)
	Game.arrival_marker = ""
	Game.arrival_facing = Vector2.ZERO
