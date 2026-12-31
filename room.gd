extends Node2D
## Puts the hero on the doorway they arrived through, restores the equipped
## item, and records the visit for the pause-screen map.

## Map id of this room, such as "d1_entrance" (see dungeon_map_data.gd).
## Empty uses the scene path.
@export var room_id: String = ""
## Dungeon this room belongs to. Sets Game.current_dungeon_id on entry, so
## small keys, the Dungeon Map, Wayfinder, and Boss Key count for this dungeon.
@export var dungeon_id: String = "dungeon_1"


func _ready() -> void:
	if dungeon_id != "":
		Game.current_dungeon_id = dungeon_id
	Game.mark_room_visited(room_id if room_id != "" else scene_file_path)
	PlaceholderTiles.apply(self)
	if room_id.begins_with("d1_"):
		EmberCryptLook.apply(self)
	elif room_id.begins_with("d2_"):
		HangingCanopyLook.apply(self)
	elif room_id.begins_with("d3_"):
		SkyShrineLook.apply(self)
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
