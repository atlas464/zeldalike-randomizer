extends "res://tests/assertions.gd"
## Dungeon 3 wind mechanics: wind wheels, wind lifts, wind seals and the
## (currently unplaced) wind bridge. Save/load round trips live in
## test_d3_saved_flags.gd.

const Helpers := preload("res://tests/helpers.gd")
const FAN := "res://items/galeleaf_fan.tres"


func _fan() -> ItemData:
	return load(FAN) as ItemData


func _spawn(path: String, parent: Node = null) -> Node:
	var node := Helpers.packed(path).instantiate()
	var host := parent if parent != null else tree.root
	host.add_child(node)
	await Helpers.wait_frames(tree)
	return node


func _art_region(node: Node) -> Rect2:
	var art := node.get_node_or_null("Art") as Sprite2D
	return art.region_rect if art != null else Rect2()


# --- Wind wheel -------------------------------------------------------------

func test_wind_wheel_spins_only_for_a_galeleaf_fan_gust() -> void:
	var wheel := await _spawn("res://wind_wheel.tscn") as WindWheel
	wheel.flag_id = "test_wheel_item"
	assert_false(wheel.is_spun)
	wheel.receive_gust(Vector2.RIGHT, null)
	assert_false(wheel.is_spun, "a gust with no item does not spin the wheel")
	wheel.receive_gust(Vector2.RIGHT, load("res://items/bow.tres") as ItemData)
	assert_false(wheel.is_spun, "a non-fan item does not spin the wheel")
	assert_false(Game.has_flag("test_wheel_item"))
	wheel.receive_gust(Vector2.RIGHT, _fan())
	assert_true(wheel.is_spun, "a Galeleaf Fan gust spins the wheel")
	assert_true(Game.has_flag("test_wheel_item"), "spinning saves the wheel flag")
	assert_eq(_art_region(wheel), Rect2(32, 0, 32, 32), "spun wheel shows the spun art")
	Helpers.free_node(wheel)


func test_wind_wheel_spins_from_any_direction_and_only_once() -> void:
	var wheel := await _spawn("res://wind_wheel.tscn") as WindWheel
	wheel.flag_id = "test_wheel_dir"
	wheel.receive_gust(Vector2.UP, _fan())
	assert_true(wheel.is_spun, "wheels accept a gust from any side")
	wheel.spin()
	wheel.receive_gust(Vector2.DOWN, _fan())
	assert_true(wheel.is_spun, "a second spin is a no-op")
	assert_true(Game.has_flag("test_wheel_dir"))
	Helpers.free_node(wheel)


func test_wind_wheel_starts_spun_when_its_flag_is_saved() -> void:
	Game.set_flag("test_wheel_reload")
	var wheel := Helpers.packed("res://wind_wheel.tscn").instantiate() as WindWheel
	wheel.flag_id = "test_wheel_reload"
	tree.root.add_child(wheel)
	await Helpers.wait_frames(tree)
	assert_true(wheel.is_spun, "saved flag keeps the wheel spun")
	assert_eq(_art_region(wheel), Rect2(32, 0, 32, 32), "restored wheel shows the spun art")
	Helpers.free_node(wheel)


func test_wind_wheel_flag_falls_back_to_the_node_key() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_hub.tscn")
	var wheel := scene.get_node("HubVane") as WindWheel
	assert_eq(wheel.get_flag_id(), "d3_hub_vane")
	wheel.flag_id = ""
	assert_eq(wheel.get_flag_id(), Game.node_key(wheel), "empty flag id uses room path#node name")
	assert_true(wheel.get_flag_id().ends_with("#HubVane"))


func test_wind_wheel_opens_its_linked_door() -> void:
	var host := Node2D.new()
	tree.root.add_child(host)
	var door := Helpers.packed("res://door.tscn").instantiate() as Door
	door.name = "SealedDoor"
	host.add_child(door)
	var wheel := Helpers.packed("res://wind_wheel.tscn").instantiate() as WindWheel
	wheel.name = "DoorWheel"
	wheel.flag_id = "test_wheel_door"
	wheel.opens_door_path = NodePath("../SealedDoor")
	host.add_child(wheel)
	await Helpers.wait_frames(tree)
	door.set_sealed(true)
	wheel.receive_gust(Vector2.RIGHT, _fan())
	assert_true(wheel.is_spun)
	assert_false(door._sealed, "spinning the wheel unseals its linked door")
	Helpers.free_node(host)


func test_east_lock_wheel_opens_the_way_to_the_miniboss() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_east_lock.tscn")
	var wheel := scene.get_node("EastWheel") as WindWheel
	var player := scene.get_node("Player") as Player
	assert_false(wheel.is_spun)
	player.global_position = wheel.global_position + Vector2(-144, 0)
	player.facing_4 = Vector2.RIGHT
	GaleleafFan.use(player, _fan())
	assert_true(wheel.is_spun, "a fan gust aimed at the east wheel spins it")
	assert_true(Game.has_flag("d3_east_wheel"))
	scene = await Helpers.load_scene(tree, "res://rooms/d3_hub.tscn")
	scene = await Helpers.load_scene(tree, "res://rooms/d3_east_lock.tscn")
	wheel = scene.get_node("EastWheel") as WindWheel
	assert_true(wheel.is_spun, "spun wheel stays spun after leaving and returning")


# --- Wind lift --------------------------------------------------------------

func test_wind_lift_starts_only_after_its_wheel_is_spun() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_updraft.tscn")
	var lift := scene.get_node("UpdraftLift") as WindLift
	var wheel := scene.get_node("LiftWheel") as WindWheel
	assert_eq(lift.wheel_flag, "d3_lift_wheel")
	assert_false(lift.is_started(), "lift is off before the wheel is spun")
	assert_ne(lift._art.modulate, Color.WHITE, "unstarted lift is dimmed")
	wheel.receive_gust(Vector2.RIGHT, _fan())
	assert_true(Game.has_flag("d3_lift_wheel"))
	assert_true(lift.is_started(), "spinning the lift wheel starts the lift")
	assert_eq(lift._art.modulate, Color.WHITE, "started lift is drawn bright")


func test_wind_lift_carries_the_hero_up_once_started() -> void:
	Game.set_flag("d3_lift_wheel")
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_updraft.tscn")
	var lift := scene.get_node("UpdraftLift") as WindLift
	var player := scene.get_node("Player") as Player
	assert_true(lift.is_started(), "saved wheel flag starts the lift on room load")
	player.global_position = lift.global_position
	for _i in 6:
		await tree.physics_frame
		if tree.current_scene != scene:
			break
	await Helpers.wait_frames(tree)
	assert_eq(tree.current_scene.scene_file_path, "res://rooms/d3_2f_landing.tscn", "started lift carries the hero to 2F")


func test_wind_lift_does_not_carry_the_hero_before_it_starts() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_updraft.tscn")
	var lift := scene.get_node("UpdraftLift") as WindLift
	var player := scene.get_node("Player") as Player
	assert_false(lift.is_started())
	player.global_position = lift.global_position
	for _i in 6:
		await tree.physics_frame
	await Helpers.wait_frames(tree)
	assert_eq(tree.current_scene.scene_file_path, "res://rooms/d3_updraft.tscn", "unstarted lift leaves the hero in place")


func test_down_lift_on_2f_uses_the_same_wheel_flag() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_2f_landing.tscn")
	var lift := scene.get_node("DownLift") as WindLift
	assert_eq(lift.wheel_flag, "d3_lift_wheel")
	assert_false(lift.going_up)
	assert_false(lift.is_started())
	Game.set_flag("d3_lift_wheel")
	assert_true(lift.is_started(), "the 2F lift runs once the 1F wheel is spun")


# --- Wind seal --------------------------------------------------------------

func test_wind_seal_opens_when_the_vane_switch_is_spun() -> void:
	var seal := await _spawn("res://wind_seal.tscn") as WindSeal
	var shape := seal.get_node("CollisionShape2D") as CollisionShape2D
	await tree.physics_frame
	assert_false(shape.disabled, "seal starts closed")
	assert_eq(seal.collision_layer, 1, "closed seal blocks")
	assert_eq(_art_region(seal), Rect2(80, 96, 16, 16), "closed seal art")
	Game.vane_wheel_spun = true
	seal.refresh()
	await tree.physics_frame
	assert_true(shape.disabled, "seal opens with the vane switch")
	assert_eq(seal.collision_layer, 0, "open seal does not block")
	assert_eq(_art_region(seal), Rect2(96, 96, 16, 16), "open seal art")
	Helpers.free_node(seal)


func test_wind_seal_starts_open_when_the_vane_switch_is_saved() -> void:
	Game.vane_wheel_spun = true
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_sanctum.tscn")
	var seal := scene.get_node("WestSeal") as WindSeal
	await tree.physics_frame
	assert_true(seal.get_node("CollisionShape2D").disabled, "saved vane switch keeps the seal open")
	assert_eq(seal.collision_layer, 0)


func test_upper_vane_wheel_opens_the_2f_seals() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_2f_vane.tscn")
	var wheel := scene.get_node("UpperVane") as WindWheel
	var seal := scene.get_node("SanctumSeal") as WindSeal
	await tree.physics_frame
	assert_false(seal.get_node("CollisionShape2D").disabled, "seal is closed before the vane")
	wheel.receive_gust(Vector2.RIGHT, _fan())
	await tree.physics_frame
	assert_true(Game.vane_wheel_spun)
	assert_true(seal.get_node("CollisionShape2D").disabled, "upper vane opens the sanctum seal")


# --- Wind bridge ------------------------------------------------------------

func test_wind_bridge_turns_into_place_with_the_vane_switch() -> void:
	var bridge := await _spawn("res://wind_bridge.tscn") as WindBridge
	assert_true(bridge.is_in_group("wind_bridges"))
	assert_eq(_art_region(bridge), Rect2(16, 96, 16, 16), "bridge starts turned aside")
	Game.vane_wheel_spun = true
	bridge.refresh()
	assert_eq(_art_region(bridge), Rect2(48, 96, 16, 16), "bridge turns into place with the vane switch")
	Game.vane_wheel_spun = false
	bridge.refresh()
	assert_eq(_art_region(bridge), Rect2(16, 96, 16, 16), "bridge follows the vane switch back")
	Helpers.free_node(bridge)


func test_wind_bridge_toggles_its_gap_and_block() -> void:
	var host := Node2D.new()
	tree.root.add_child(host)
	var gap := StaticBody2D.new()
	gap.name = "Gap"
	gap.collision_layer = 1
	host.add_child(gap)
	var block := CollisionShape2D.new()
	block.name = "Block"
	block.shape = RectangleShape2D.new()
	host.add_child(block)
	var bridge := Helpers.packed("res://wind_bridge.tscn").instantiate() as WindBridge
	bridge.gap_path = NodePath("../Gap")
	bridge.block_path = NodePath("../Block")
	host.add_child(bridge)
	await Helpers.wait_frames(tree)
	await tree.physics_frame
	assert_true(gap.visible, "gap shows while the bridge is aside")
	assert_false(block.disabled, "block stops the hero while the bridge is aside")
	Game.vane_wheel_spun = true
	bridge.refresh()
	await tree.physics_frame
	assert_false(gap.visible, "gap hides once the bridge is in place")
	assert_eq(gap.collision_layer, 0, "gap stops blocking once the bridge is in place")
	assert_true(block.disabled, "block lets the hero cross once the bridge is in place")
	Helpers.free_node(host)


func test_spinning_a_wheel_refreshes_bridges_seals_and_lifts() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_updraft.tscn")
	var lift := scene.get_node("UpdraftLift") as WindLift
	var wheel := scene.get_node("LiftWheel") as WindWheel
	var seal := await _spawn("res://wind_seal.tscn", scene) as WindSeal
	var bridge := await _spawn("res://wind_bridge.tscn", scene) as WindBridge
	wheel.receive_gust(Vector2.RIGHT, _fan())
	assert_true(lift.is_started(), "lift reads its own wheel flag")
	# A plain wheel does not set the vane switch, so seals and bridges stay put.
	assert_false(Game.vane_wheel_spun, "the lift wheel is not the vane switch")
	await tree.physics_frame
	assert_false(seal.get_node("CollisionShape2D").disabled, "seal ignores a non-vane wheel")
	assert_eq(_art_region(bridge), Rect2(16, 96, 16, 16), "bridge ignores a non-vane wheel")
