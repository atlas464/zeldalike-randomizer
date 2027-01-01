extends RefCounted
## Shared setup for headless tests: reset Game, load scenes, and spawn props.
## Scenes are loaded at runtime so --script does not compile Game-using
## gameplay scripts before autoloads exist.


static func game() -> Node:
	return Engine.get_main_loop().root.get_node("Game")


static func debug_mode() -> Node:
	return Engine.get_main_loop().root.get_node("DebugMode")


static func reset_run() -> void:
	var g := game()
	g.arrival_marker = ""
	g.arrival_facing = Vector2.ZERO
	g.equipped_path = ""
	g.collected_paths = PackedStringArray()
	g.owned_paths = {}
	g.switch_smashed = false
	g.current_dungeon_id = "dungeon_1"
	g.small_keys_by_dungeon = {}
	g.dungeon_maps = {}
	g.wayfinders = {}
	g.boss_keys = {}
	g.unlocked_doors = {}
	g.opened_chests = {}
	g.room_flags = {}
	g.visited_rooms = {}
	g.current_room_id = ""
	g.player_max_health = 6
	g.player_health = 6
	g.currency = 0
	g._defeated = {}
	g.load_vanilla_placements()
	debug_mode().infinite_health = false
	debug_mode().infinite_damage = false
	var tools: Node = Engine.get_main_loop().root.get_node_or_null("DebugTools")
	if tools != null and tools.has_method("reset_for_tests"):
		tools.reset_for_tests()
	dismiss_overlay()


static func dismiss_overlay() -> void:
	var loop := Engine.get_main_loop() as SceneTree
	if loop == null:
		return
	var overlay := loop.root.get_node_or_null("HeldItemOverlay")
	if overlay != null and overlay.has_method("_dismiss"):
		overlay._dismiss()
	loop.paused = false


static func load_scene(tree: SceneTree, path: String) -> Node:
	var err := tree.change_scene_to_file(path)
	if err != OK:
		return null
	await tree.process_frame
	await tree.process_frame
	return tree.current_scene


static func wait_frames(tree: SceneTree, count: int = 2) -> void:
	for _i in count:
		await tree.process_frame


static func wait_seconds(tree: SceneTree, seconds: float) -> void:
	await tree.create_timer(seconds).timeout


static func packed(path: String) -> PackedScene:
	return load(path) as PackedScene


static func spawn_player(tree: SceneTree, parent: Node = null) -> Player:
	var player := packed("res://player.tscn").instantiate() as Player
	var host := parent if parent != null else tree.root
	host.add_child(player)
	await tree.process_frame
	return player


static func spawn_door(tree: SceneTree, door_id: String, dungeon_id: String = "") -> Door:
	var door := packed("res://door.tscn").instantiate() as Door
	door.requires_small_key = true
	door.door_id = door_id
	door.dungeon_id = dungeon_id
	door.target_scene_path = ""
	tree.root.add_child(door)
	await tree.process_frame
	return door


static func spawn_chest(tree: SceneTree, chest_id: String, item: ItemData) -> Chest:
	var source := game().placement_table as PlacementTable
	var table := PlacementTable.new()
	if source != null:
		table.placements = source.placements.duplicate()
	table.placements[chest_id] = item
	game().set_placement_table(table)
	var chest := packed("res://chest.tscn").instantiate() as Chest
	chest.chest_id = chest_id
	tree.root.add_child(chest)
	await tree.process_frame
	return chest


static func spawn_vine(tree: SceneTree, flag_id: String) -> VineCurtain:
	var vine := packed("res://vine_curtain.tscn").instantiate() as VineCurtain
	vine.flag_id = flag_id
	tree.root.add_child(vine)
	await wait_frames(tree)
	return vine


static func spawn_brazier(tree: SceneTree, flag_id: String, persistent: bool = true, timer_seconds: float = 0.0) -> Brazier:
	var brazier := packed("res://brazier.tscn").instantiate() as Brazier
	brazier.flag_id = flag_id
	brazier.persistent = persistent
	brazier.timer_seconds = timer_seconds
	tree.root.add_child(brazier)
	await wait_frames(tree)
	return brazier


static func spawn_gate(tree: SceneTree, flag_id: String) -> LitGate:
	var gate := packed("res://lit_gate.tscn").instantiate() as LitGate
	gate.flag_id = flag_id
	tree.root.add_child(gate)
	await wait_frames(tree)
	return gate


## door.gd only walks through after a key spend if the hero is still inside Sense.
static func stand_in_doorway(tree: SceneTree, player: Player, door: Door) -> void:
	var sense := door.get_node_or_null("Sense") as Node2D
	player.global_position = sense.global_position if sense != null else door.global_position
	await tree.physics_frame
	await tree.physics_frame
	# Doors only react when the hero pushes into them, so hold that direction.
	push_into_door(door)


## Holds the movement input that walks the hero into this doorway.
static func push_into_door(door: Door) -> void:
	release_door_push()
	var out := -door.global_transform.y.normalized()
	if out.x > 0.3:
		Input.action_press("move_right")
	elif out.x < -0.3:
		Input.action_press("move_left")
	if out.y > 0.3:
		Input.action_press("move_down")
	elif out.y < -0.3:
		Input.action_press("move_up")


static func release_door_push() -> void:
	for a in ["move_right", "move_left", "move_down", "move_up"]:
		Input.action_release(a)


static func free_node(node: Node) -> void:
	if node != null and is_instance_valid(node):
		node.queue_free()


## Waits up to max_frames, releasing the door push as soon as the scene changes
## so the arriving hero does not keep walking.
static func wait_for_scene_change(tree: SceneTree, from_path: String, max_frames: int = 12) -> void:
	for i in max_frames:
		await tree.process_frame
		if tree.current_scene != null and tree.current_scene.scene_file_path != from_path:
			break
	release_door_push()
	await tree.physics_frame
