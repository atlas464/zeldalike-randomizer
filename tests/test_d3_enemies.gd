extends "res://tests/assertions.gd"
## Dungeon 3 enemies and boss: Gustwing, Rootbound Husk, Vane Sentinel and
## Stormcrown Roc. Covers spawn, HP, sword damage, fan gusts, and the Roc
## resetting the boss-room wheels when its grounded time runs out.

const Helpers := preload("res://tests/helpers.gd")
const FAN := "res://items/galeleaf_fan.tres"


func _fan() -> ItemData:
	return load(FAN) as ItemData


func _boss_room() -> Node:
	return await Helpers.load_scene(tree, "res://rooms/d3_boss_room.tscn")


# --- Gustwing ---------------------------------------------------------------

func test_gustwing_spawns_with_5_hp() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_hub.tscn")
	var bird := scene.get_node_or_null("Gustwing") as Gustwing
	assert_not_null(bird, "hub has a Gustwing")
	if bird == null:
		return
	assert_eq(bird.max_health, 5)
	assert_eq(bird.health, 5)
	assert_eq(bird.contact_damage, 1, "Gustwing deals 1 contact damage")
	assert_false(bird.is_dead)
	assert_true(bird.is_in_group("enemies"))


func test_gustwing_takes_sword_damage_and_dies_at_zero() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_hub.tscn")
	var bird := scene.get_node("Gustwing") as Gustwing
	bird.take_damage(1)
	assert_eq(bird.health, 4, "sword hit removes 1 HP")
	bird.take_damage(0)
	assert_eq(bird.health, 4, "zero damage is ignored")
	for _i in 4:
		bird.take_damage(1)
	assert_eq(bird.health, 0)
	assert_true(bird.is_dead, "Gustwing dies at 0 HP")
	assert_true(Game.is_defeated(bird), "defeat is recorded")


func test_gustwing_fan_gust_pushes_and_stuns_it() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_hub.tscn")
	var bird := scene.get_node("Gustwing") as Gustwing
	var before := bird.global_position
	bird.receive_gust(Vector2.RIGHT, null)
	assert_true(is_equal_approx(bird.global_position.x - before.x, 120.0), "gust pushes the Gustwing 120 px")
	assert_eq(bird._phase, Gustwing.Phase.STUNNED, "gust stuns the Gustwing")
	assert_eq(bird.health, 5, "gust deals no damage")
	bird.receive_gust(Vector2.RIGHT, null)
	bird.take_damage(5)
	var dead_pos := bird.global_position
	bird.receive_gust(Vector2.RIGHT, null)
	assert_eq(bird.global_position, dead_pos, "a dead Gustwing ignores gusts")


# --- Rootbound Husk ---------------------------------------------------------

func test_rootbound_husk_spawns_with_6_hp() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_east_lock.tscn")
	var husk := scene.get_node_or_null("Husk") as RootboundHusk
	assert_not_null(husk, "east lock hall has a Rootbound Husk")
	if husk == null:
		return
	assert_eq(husk.max_health, 6)
	assert_eq(husk.health, 6)
	assert_eq(husk.contact_damage, 1, "Rootbound Husk deals 1 contact damage")
	assert_true(husk.is_in_group("enemies"))


func test_rootbound_husk_takes_sword_damage_and_dies_at_zero() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_east_lock.tscn")
	var husk := scene.get_node("Husk") as RootboundHusk
	husk.take_damage(2)
	assert_eq(husk.health, 4)
	for _i in 4:
		husk.take_damage(1)
	assert_eq(husk.health, 0)
	assert_true(husk.is_dead, "Rootbound Husk dies at 0 HP")


func test_rootbound_husk_fan_gust_staggers_it() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_east_lock.tscn")
	var husk := scene.get_node("Husk") as RootboundHusk
	var before := husk.global_position
	husk.receive_gust(Vector2.LEFT, null)
	assert_true(is_equal_approx(before.x - husk.global_position.x, 96.0), "gust pushes the husk 96 px")
	assert_eq(husk._phase, RootboundHusk.Phase.STAGGER, "gust staggers the husk")
	assert_eq(husk.health, 6, "gust deals no damage")


# --- Vane Sentinel ----------------------------------------------------------

func test_vane_sentinel_spawns_with_16_hp() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_miniboss.tscn")
	var boss := scene.get_node_or_null("Sentinel") as VaneSentinel
	assert_not_null(boss, "mini-boss room has the Vane Sentinel")
	if boss == null:
		return
	assert_eq(boss.max_health, 16)
	assert_eq(boss.health, 16)
	assert_eq(boss.contact_damage, 1)
	assert_eq(boss._phase, VaneSentinel.Phase.CLAP_TELL, "starts in its clap tell")


func test_vane_sentinel_front_hits_deflect_while_spinning() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_miniboss.tscn")
	var boss := scene.get_node("Sentinel") as VaneSentinel
	boss.set_physics_process(false)
	boss._phase = VaneSentinel.Phase.CLAP
	boss._facing = Vector2.DOWN
	boss.take_damage(1, Vector2.UP)
	assert_eq(boss.health, 16, "front hit while spinning deflects")
	boss.take_damage(1, Vector2.DOWN)
	assert_eq(boss.health, 15, "hit from behind while spinning damages")
	boss._phase = VaneSentinel.Phase.CLAP_OPEN
	boss.take_damage(1, Vector2.UP)
	assert_eq(boss.health, 14, "front hit during the open pause damages")
	boss.take_damage(1, Vector2.UP, _fan())
	assert_eq(boss.health, 14, "an item hit does not damage the sentinel")


func test_vane_sentinel_fan_gust_opens_a_sword_window() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_miniboss.tscn")
	var boss := scene.get_node("Sentinel") as VaneSentinel
	boss.set_physics_process(false)
	boss._phase = VaneSentinel.Phase.SWEEP
	boss.receive_gust(Vector2.UP, null)
	assert_eq(boss._phase, VaneSentinel.Phase.SWEEP, "a gust with no item is ignored")
	boss.receive_gust(Vector2.UP, _fan())
	assert_eq(boss._phase, VaneSentinel.Phase.CLAP_OPEN, "fan gust stalls the blades")
	boss._facing = Vector2.DOWN
	boss.take_damage(1, Vector2.UP)
	assert_eq(boss.health, 15, "front sword hit lands during the stall")


func test_vane_sentinel_dies_at_zero() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d3_miniboss.tscn")
	var boss := scene.get_node("Sentinel") as VaneSentinel
	boss.set_physics_process(false)
	boss._phase = VaneSentinel.Phase.CLAP_OPEN
	boss.take_damage(16)
	assert_eq(boss.health, 0)
	assert_true(boss.is_dead)


# --- Stormcrown Roc ---------------------------------------------------------

func test_stormcrown_roc_spawns_with_24_hp() -> void:
	var scene: Node = await _boss_room()
	var roc := scene.get_node_or_null("Roc") as StormcrownRoc
	assert_not_null(roc, "boss room has the Stormcrown Roc")
	if roc == null:
		return
	assert_eq(roc.max_health, 24)
	assert_eq(roc.health, 24)
	assert_eq(roc.contact_damage, 1)
	assert_true(scene.get_node("WheelWest") is WindWheel)
	assert_true(scene.get_node("WheelEast") is WindWheel)


func test_stormcrown_roc_sword_hits_only_while_grounded() -> void:
	var scene: Node = await _boss_room()
	var roc := scene.get_node("Roc") as StormcrownRoc
	roc.set_physics_process(false)
	roc.take_damage(1)
	assert_eq(roc.health, 24, "flying Roc shrugs off sword hits")
	roc.ground()
	roc.take_damage(1)
	assert_eq(roc.health, 23, "grounded Roc takes sword damage")
	roc.take_damage(1, Vector2.ZERO, load("res://items/bow.tres") as ItemData)
	assert_eq(roc.health, 23, "a non-fan item does not damage the Roc")


func test_stormcrown_roc_fan_hit_extends_grounding_below_16_hp() -> void:
	var scene: Node = await _boss_room()
	var roc := scene.get_node("Roc") as StormcrownRoc
	roc.set_physics_process(false)
	roc.ground()
	roc.take_damage(1, Vector2.ZERO, _fan())
	assert_eq(roc.health, 23, "fan hit above 16 HP damages like the sword")
	roc.health = 16
	roc._ground_left = 1.0
	roc.take_damage(1, Vector2.ZERO, _fan())
	assert_eq(roc.health, 16, "fan hit at 16 HP or less deals no damage")
	assert_true(is_equal_approx(roc._ground_left, StormcrownRoc.GROUND_TIME + 1.0), "fan hit at 16 HP or less extends grounding by 1 s")


func test_stormcrown_roc_grounds_when_a_side_wheel_is_spun() -> void:
	var scene: Node = await _boss_room()
	var roc := scene.get_node("Roc") as StormcrownRoc
	var west := scene.get_node("WheelWest") as WindWheel
	roc.set_physics_process(false)
	roc._physics_process(0.1)
	assert_eq(roc._ground_left, 0.0, "Roc stays flying with no wheel spun")
	west.receive_gust(Vector2.RIGHT, _fan())
	roc._physics_process(0.1)
	assert_true(roc._ground_left > 0.0, "spinning a side wheel grounds the Roc")
	assert_true(is_equal_approx(roc._ground_left, StormcrownRoc.GROUND_TIME - 0.1), "grounded for 5 s")


func test_stormcrown_roc_resets_boss_wheels_when_grounding_ends() -> void:
	var scene: Node = await _boss_room()
	var roc := scene.get_node("Roc") as StormcrownRoc
	var west := scene.get_node("WheelWest") as WindWheel
	var east := scene.get_node("WheelEast") as WindWheel
	roc.set_physics_process(false)
	west.receive_gust(Vector2.RIGHT, _fan())
	Game.set_flag("d3_unrelated_flag")
	Game.set_flag("d3_lift_wheel")
	Game.vane_wheel_spun = true
	roc._physics_process(0.1)
	assert_true(west.is_spun, "wheel stays spun while the Roc is grounded")
	assert_true(Game.has_flag("d3_boss_wheel_west"))
	roc._physics_process(StormcrownRoc.GROUND_TIME)
	assert_true(roc._ground_left <= 0.0, "grounding has ended")
	assert_false(west.is_spun, "west wheel resets when grounding ends")
	assert_false(east.is_spun, "east wheel resets when grounding ends")
	assert_false(Game.has_flag("d3_boss_wheel_west"), "west wheel flag is cleared")
	assert_false(Game.has_flag("d3_boss_wheel_east"), "east wheel flag is cleared")
	assert_true(Game.has_flag("d3_unrelated_flag"), "unrelated flags are kept")
	assert_true(Game.has_flag("d3_lift_wheel"), "other rooms' wheel flags are kept")
	assert_true(Game.vane_wheel_spun, "the Upper Vane Switch is kept")
	west.receive_gust(Vector2.RIGHT, _fan())
	assert_true(west.is_spun, "reset wheel can be spun again")
	roc._physics_process(0.1)
	assert_true(roc._ground_left > 0.0, "spinning again grounds the Roc again")


func test_stormcrown_roc_reset_clears_every_wheel_in_the_loaded_room() -> void:
	var scene: Node = await _boss_room()
	var roc := scene.get_node("Roc") as StormcrownRoc
	var east := scene.get_node("WheelEast") as WindWheel
	roc.set_physics_process(false)
	east.receive_gust(Vector2.LEFT, _fan())
	roc.ground()
	roc._reset_wheels()
	assert_false(east.is_spun)
	assert_false(Game.has_flag("d3_boss_wheel_east"))
	assert_eq(east._art.region_rect, Rect2(0, 0, 32, 32), "reset wheel shows the unspun art")


func test_stormcrown_roc_dies_at_zero() -> void:
	var scene: Node = await _boss_room()
	var roc := scene.get_node("Roc") as StormcrownRoc
	roc.set_physics_process(false)
	roc.ground()
	roc.take_damage(24)
	assert_eq(roc.health, 0)
	assert_true(roc.is_dead)
	assert_true(Game.is_defeated(roc), "boss defeat is recorded")
