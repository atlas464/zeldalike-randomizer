extends "res://tests/assertions.gd"
## New Dungeon 3 enemies deal 1 damage and use the spec HP values.

const Helpers := preload("res://tests/helpers.gd")


func test_regular_dungeon3_enemies_have_spec_hp_and_one_damage() -> void:
	var wing := (load("res://gustwing.tscn") as PackedScene).instantiate() as Gustwing
	var husk := (load("res://rootbound_husk.tscn") as PackedScene).instantiate() as RootboundHusk
	tree.root.add_child(wing)
	tree.root.add_child(husk)
	await Helpers.wait_frames(tree)
	assert_eq(wing.max_health, 5)
	assert_eq(wing.contact_damage, 1)
	assert_eq(husk.max_health, 6)
	assert_eq(husk.contact_damage, 1)
	Helpers.free_node(wing)
	Helpers.free_node(husk)


func test_miniboss_and_boss_hp() -> void:
	var mini := (load("res://vane_sentinel.tscn") as PackedScene).instantiate() as VaneSentinel
	var boss := (load("res://stormcrown_roc.tscn") as PackedScene).instantiate() as StormcrownRoc
	tree.root.add_child(mini)
	tree.root.add_child(boss)
	await Helpers.wait_frames(tree)
	assert_eq(mini.max_health, 16)
	assert_eq(mini.contact_damage, 1)
	assert_eq(boss.max_health, 24)
	assert_eq(boss.contact_damage, 1)
	Helpers.free_node(mini)
	Helpers.free_node(boss)
