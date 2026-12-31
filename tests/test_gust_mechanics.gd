extends "res://tests/assertions.gd"
## Dungeon 3 gust mechanics: gust blocks, gust lanes, fog banks, shortcut
## gates, and the Dungeon 1 channel links and receivers. Save/load round trips
## live in test_d3_saved_flags.gd.

const Helpers := preload("res://tests/helpers.gd")
const FAN := "res://items/galeleaf_fan.tres"


func _fan() -> ItemData:
	return load(FAN) as ItemData


## Area overlap lists update on physics frames; wait until the lane sees a body.
func _wait_overlap(lane: GustLane) -> void:
	for _i in 10:
		await tree.physics_frame
		if not lane.get_overlapping_bodies().is_empty():
			return


func _spawn(path: String) -> Node:
	var node := Helpers.packed(path).instantiate()
	tree.root.add_child(node)
	await Helpers.wait_frames(tree)
	return node


# --- Gust block -------------------------------------------------------------

func test_gust_block_needs_a_fan_gust_from_the_loft_side() -> void:
	var block := await _spawn("res://gust_block.tscn") as GustBlock
	block.flag_id = "test_block_side"
	assert_eq(block.required_from, Vector2.LEFT, "default loft side is the left")
	# required_from is compared with the gust's travel direction: the default
	# LEFT accepts a gust blowing to the left.
	block.receive_gust(Vector2.RIGHT, _fan())
	assert_false(block.is_cleared, "a gust blowing the other way does not move the block")
	block.receive_gust(Vector2.LEFT, null)
	assert_false(block.is_cleared, "a gust with no item does not move the block")
	block.receive_gust(Vector2.LEFT, load("res://items/bow.tres") as ItemData)
	assert_false(block.is_cleared, "a non-fan item does not move the block")
	assert_false(Game.has_flag("test_block_side"))
	block.receive_gust(Vector2.LEFT, _fan())
	assert_true(block.is_cleared, "a fan gust blowing to the left clears the block")
	assert_true(Game.has_flag("test_block_side"), "clearing saves the block flag")
	Helpers.free_node(block)


func test_gust_block_clears_moves_aside_and_stops_blocking() -> void:
	var block := await _spawn("res://gust_block.tscn") as GustBlock
	block.flag_id = "test_block_clear"
	block.position = Vector2(100, 90)
	block.required_from = Vector2.ZERO
	var shape := block.get_node("CollisionShape2D") as CollisionShape2D
	await tree.physics_frame
	assert_false(shape.disabled, "wedged block is solid")
	block.receive_gust(Vector2.UP, _fan())
	await tree.physics_frame
	assert_true(block.is_cleared, "zero required_from accepts any gust direction")
	assert_eq(block.global_position, block.cleared_position, "cleared block moves to its cleared position")
	assert_true(shape.disabled, "cleared block is passable")
	assert_eq(block.collision_layer, 0)
	block.clear()
	assert_true(block.is_cleared, "a second clear is a no-op")
	Helpers.free_node(block)


func test_gust_block_starts_cleared_when_its_flag_is_saved() -> void:
	Game.set_flag("test_block_reload")
	var block := Helpers.packed("res://gust_block.tscn").instantiate() as GustBlock
	block.flag_id = "test_block_reload"
	tree.root.add_child(block)
	await Helpers.wait_frames(tree)
	await tree.physics_frame
	assert_true(block.is_cleared, "saved flag keeps the block cleared")
	assert_eq(block.global_position, block.cleared_position)
	assert_true(block.get_node("CollisionShape2D").disabled)
	Helpers.free_node(block)


func test_item_vault_block_accepts_a_fan_gust_from_the_hero() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_item_vault.tscn")
	var block := scene.get_node("PushBlock") as GustBlock
	var player := scene.get_node("Player") as Player
	assert_eq(block.required_from, Vector2.ZERO, "item vault block accepts any side")
	player.global_position = block.global_position + Vector2(0, 144)
	player.facing_4 = Vector2.UP
	GaleleafFan.use(player, _fan())
	assert_true(block.is_cleared, "fan gust from the hero clears the vault block")
	assert_true(Game.has_flag("d3_item_block"))


# --- Gust lane --------------------------------------------------------------

func test_gust_lane_pushes_the_hero_along_its_direction() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_west_wind.tscn")
	var lane := scene.get_node("WindLane") as GustLane
	var player := scene.get_node("Player") as Player
	assert_eq(lane.push_dir, Vector2.RIGHT)
	player.global_position = lane.global_position
	await _wait_overlap(lane)
	var before := player.global_position
	var health := Game.player_health
	lane._physics_process(0.5)
	assert_true(player.global_position.x > before.x, "lane pushes the hero right")
	assert_true(is_equal_approx(player.global_position.x - before.x, lane.push_speed * 0.5), "push distance is speed times delta")
	assert_true(is_equal_approx(player.global_position.y, before.y), "horizontal lane does not move the hero vertically")
	assert_eq(Game.player_health, health, "gust lanes deal no damage")


func test_gust_lane_does_not_push_the_hero_past_the_room_edge() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_west_wind.tscn")
	var lane := scene.get_node("WindLane") as GustLane
	var player := scene.get_node("Player") as Player
	player.global_position = lane.global_position
	await _wait_overlap(lane)
	player.global_position = Vector2(1794.0, lane.global_position.y)
	lane.push_dir = Vector2.RIGHT
	lane._physics_process(0.5)
	assert_true(is_equal_approx(player.global_position.x, 1794.0), "lane never pushes past x 1800")
	player.global_position = Vector2(126.0, lane.global_position.y)
	lane.push_dir = Vector2.LEFT
	lane._physics_process(0.5)
	assert_true(is_equal_approx(player.global_position.x, 126.0), "lane never pushes past x 120")


func test_gust_lane_leaves_the_hero_alone_outside_it() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_west_wind.tscn")
	var lane := scene.get_node("WindLane") as GustLane
	var player := scene.get_node("Player") as Player
	player.global_position = lane.global_position + Vector2(0, -270)
	for _i in 4:
		await tree.physics_frame
	var before := player.global_position
	lane._physics_process(0.5)
	assert_eq(player.global_position, before, "hero outside the lane is not pushed")


func test_gust_lane_shape_matches_its_size() -> void:
	var lane := await _spawn("res://gust_lane.tscn") as GustLane
	lane.size = Vector2(96, 384)
	lane.push_dir = Vector2(0, -1)
	lane._ready()
	var shape := (lane.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	assert_eq(shape.size, Vector2(96, 384), "lane collision matches its size")
	assert_eq(lane.collision_mask, 2, "lane senses the player layer")
	Helpers.free_node(lane)


# --- Fog bank ---------------------------------------------------------------

func test_fog_bank_clears_only_for_a_fan_gust() -> void:
	var fog := await _spawn("res://fog_bank.tscn") as FogBank
	fog.flag_id = "test_fog"
	var shape := fog.get_node("CollisionShape2D") as CollisionShape2D
	await tree.physics_frame
	assert_false(fog.is_cleared)
	assert_false(shape.disabled, "fog blocks while present")
	fog.receive_gust(Vector2.RIGHT, null)
	fog.receive_gust(Vector2.RIGHT, load("res://items/bow.tres") as ItemData)
	assert_false(fog.is_cleared, "only the Galeleaf Fan clears fog")
	assert_false(Game.has_flag("test_fog"))
	fog.receive_gust(Vector2.LEFT, _fan())
	await tree.physics_frame
	assert_true(fog.is_cleared, "a fan gust from any side clears fog")
	assert_true(Game.has_flag("test_fog"), "clearing saves the fog flag")
	assert_true(shape.disabled, "cleared fog is passable")
	assert_eq(fog.collision_layer, 0)
	fog.clear()
	assert_true(fog.is_cleared, "a second clear is a no-op")
	Helpers.free_node(fog)


func test_fog_bank_starts_cleared_when_its_flag_is_saved() -> void:
	Game.set_flag("test_fog_reload")
	var fog := Helpers.packed("res://fog_bank.tscn").instantiate() as FogBank
	fog.flag_id = "test_fog_reload"
	tree.root.add_child(fog)
	await Helpers.wait_frames(tree)
	await tree.physics_frame
	assert_true(fog.is_cleared, "saved flag keeps the fog cleared")
	assert_false(fog.visible, "restored fog is hidden")
	assert_true(fog.get_node("CollisionShape2D").disabled)
	Helpers.free_node(fog)


func test_fog_bank_shape_matches_its_tile_size() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_north_fog.tscn")
	var west := scene.get_node("FogWest") as FogBank
	var north := scene.get_node("FogNorth") as FogBank
	var west_shape := (west.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	var north_shape := (north.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	assert_eq(west_shape.size, Vector2(96, 192), "1x2 fog bank")
	assert_eq(north_shape.size, Vector2(192, 96), "2x1 fog bank")


# --- Shortcut gate ----------------------------------------------------------

func test_shortcut_gate_unlock_opens_it_and_saves_the_flag() -> void:
	var gate := await _spawn("res://shortcut_gate.tscn") as ShortcutGate
	gate.flag_id = "test_shortcut"
	var shape := gate.get_node("CollisionShape2D") as CollisionShape2D
	await tree.physics_frame
	assert_false(gate.is_open)
	assert_false(shape.disabled, "closed shortcut is solid")
	gate.unlock()
	await tree.physics_frame
	assert_true(gate.is_open, "unlock opens the shortcut")
	assert_true(Game.has_flag("test_shortcut"), "unlocking saves the shortcut flag")
	assert_true(shape.disabled, "open shortcut is passable")
	assert_false(gate.get_node("Sprite2D").visible, "open shortcut hides its sprite")
	gate.unlock()
	assert_true(gate.is_open, "a second unlock is a no-op")
	Helpers.free_node(gate)


func test_shortcut_gate_starts_open_when_its_flag_is_saved() -> void:
	Game.set_flag("test_shortcut_reload")
	var gate := Helpers.packed("res://shortcut_gate.tscn").instantiate() as ShortcutGate
	gate.flag_id = "test_shortcut_reload"
	tree.root.add_child(gate)
	await Helpers.wait_frames(tree)
	await tree.physics_frame
	assert_true(gate.is_open, "saved flag keeps the shortcut open")
	assert_true(gate.get_node("CollisionShape2D").disabled)
	Helpers.free_node(gate)


func test_shortcut_gate_opens_when_the_hero_touches_the_marked_side() -> void:
	# Spawned on its own so no room_unlock node sets the flag first.
	# The gate looks for current_scene/Player, so use a loaded room as the host
	# and leave the runner's current_scene alone for later suites.
	var host: Node = await Helpers.load_scene(tree, "res://rooms/d3_entrance.tscn")
	var player := host.get_node("Player") as Player
	var gate := Helpers.packed("res://shortcut_gate.tscn").instantiate() as ShortcutGate
	gate.flag_id = "test_shortcut_touch"
	gate.unlock_on_touch = true
	gate.position = Vector2(960, 720)
	player.global_position = gate.position + Vector2(0, -360)
	host.add_child(gate)
	await Helpers.wait_frames(tree)
	await Helpers.wait_frames(tree, 3)
	assert_false(gate.is_open, "gate stays shut while the hero is away")
	player.global_position = gate.global_position + Vector2(0, -60)
	await Helpers.wait_frames(tree, 3)
	assert_true(gate.is_open, "touching the marked side opens the shortcut")
	assert_true(Game.has_flag("test_shortcut_touch"))
	Helpers.free_node(gate)


func test_entering_the_marked_side_room_unlocks_the_shortcut() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_east_lock.tscn")
	var far := scene.get_node("ShortcutGate") as ShortcutGate
	await Helpers.wait_frames(tree)
	assert_false(far.is_open, "east lock side stays shut before the vault is entered")
	scene = await Helpers.load_scene(tree, "res://rooms/d3_ne_vault.tscn")
	assert_true(Game.has_flag("d3_shortcut_ne_vault"), "entering the vault sets the shortcut flag")
	scene = await Helpers.load_scene(tree, "res://rooms/d3_east_lock.tscn")
	far = scene.get_node("ShortcutGate") as ShortcutGate
	await Helpers.wait_frames(tree)
	await tree.physics_frame
	assert_true(far.is_open, "east lock side is open after visiting the vault")
	assert_true(far.get_node("CollisionShape2D").disabled)


func test_shortcut_gate_far_side_does_not_open_on_touch() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_sanctum.tscn")
	var gate := scene.get_node("ShortcutGate") as ShortcutGate
	var player := scene.get_node("Player") as Player
	assert_false(gate.unlock_on_touch, "sanctum side is the far side")
	player.global_position = gate.global_position + Vector2(0, 60)
	await Helpers.wait_frames(tree, 3)
	assert_false(gate.is_open, "far side stays shut on touch")
	assert_false(Game.has_flag("d3_shortcut_boss_key"))
	Game.set_flag("d3_shortcut_boss_key")
	await Helpers.wait_frames(tree, 3)
	await tree.physics_frame
	assert_true(gate.is_open, "far side opens once the marked side unlocked it")


# --- Channel link and receiver ---------------------------------------------

func test_channel_link_lights_when_its_source_brazier_lights() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_east_channel.tscn")
	var link := scene.get_node("ChannelLink") as ChannelLink
	var brazier := scene.get_node("ChannelBrazier") as Brazier
	var barrier := scene.get_node("LockBarrier") as LitGate
	assert_eq(link.get_flag_id(), "d1_channel_east")
	assert_false(Game.has_flag("d1_channel_east"))
	assert_false(barrier.is_open)
	brazier.ignite()
	await Helpers.wait_frames(tree)
	assert_true(Game.has_flag("d1_channel_east"), "lighting the source sets the channel flag")
	assert_true(barrier.is_open, "linked gate opens")
	scene = await Helpers.load_scene(tree, "res://rooms/d1_entrance.tscn")
	scene = await Helpers.load_scene(tree, "res://rooms/d1_east_channel.tscn")
	barrier = scene.get_node("LockBarrier") as LitGate
	assert_true(barrier.is_open, "linked gate stays open after leaving and returning")


func test_channel_link_restores_from_its_saved_flag() -> void:
	Game.set_flag("d1_channel_east")
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_east_channel.tscn")
	var barrier := scene.get_node("LockBarrier") as LitGate
	await Helpers.wait_frames(tree)
	assert_true(barrier.is_open, "saved channel flag opens the linked gate on room load")


func test_channel_receiver_applies_the_linked_channel_flag() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_west_brazier.tscn")
	var brazier := scene.get_node("ChannelBrazier") as Brazier
	assert_false(brazier.is_lit, "receiver does nothing before the hub channel is lit")
	Game.set_flag("d1_channel_hub")
	scene = await Helpers.load_scene(tree, "res://rooms/d1_entrance.tscn")
	scene = await Helpers.load_scene(tree, "res://rooms/d1_west_brazier.tscn")
	brazier = scene.get_node("ChannelBrazier") as Brazier
	assert_true(brazier.is_lit, "receiver lights its brazier when the watched channel flag is set")


func test_hub_channel_link_reaches_the_west_receiver() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_central_hub.tscn")
	var link := scene.get_node("ChannelLink") as ChannelLink
	var brazier := scene.get_node("HubBrazier") as Brazier
	assert_eq(link.get_flag_id(), "d1_channel_hub")
	brazier.ignite()
	await Helpers.wait_frames(tree)
	assert_true(Game.has_flag("d1_channel_hub"), "hub link sets its channel flag")
	scene = await Helpers.load_scene(tree, "res://rooms/d1_west_brazier.tscn")
	var west := scene.get_node("ChannelBrazier") as Brazier
	assert_true(west.is_lit, "west receiver lights from the hub channel")
