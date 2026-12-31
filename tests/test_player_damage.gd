extends "res://tests/assertions.gd"
## Damage lowers health, i-frames block a second hit, and 0 health respawns
## the hero at full health.

const Helpers := preload("res://tests/helpers.gd")


func test_damage_player_reduces_health_and_stops_at_zero() -> void:
	assert_eq(Game.player_health, 6)
	assert_eq(Game.damage_player(2), 4)
	assert_eq(Game.player_health, 4)
	assert_eq(Game.damage_player(0), 4, "zero damage is ignored")
	assert_eq(Game.damage_player(99), 0)
	assert_eq(Game.player_health, 0)


func test_heal_does_not_exceed_max_health() -> void:
	Game.damage_player(3)
	Game.heal_player(1)
	assert_eq(Game.player_health, 4)
	Game.heal_player(20)
	assert_eq(Game.player_health, Game.player_max_health)


func test_take_damage_starts_invulnerability() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://overworld.tscn")
	assert_not_null(scene)
	var player := scene.get_node("Player") as Player
	player.take_damage(2)
	assert_eq(Game.player_health, 4)
	assert_true(player.is_invulnerable())
	player.take_damage(2)
	assert_eq(Game.player_health, 4, "a second hit during i-frames is ignored")
	await Helpers.wait_seconds(tree, player.invulnerable_time + 0.05)
	assert_false(player.is_invulnerable())
	player.take_damage(2)
	assert_eq(Game.player_health, 2)


func test_dungeon_defeat_respawns_at_the_entrance_with_full_health() -> void:
	var emberseed := load("res://items/emberseed.tres") as ItemData
	Game.collect_item(emberseed)
	Game.equip(emberseed)
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_west_brazier.tscn")
	assert_not_null(scene)
	var player := scene.get_node("Player") as Player
	player.take_damage(99)
	assert_eq(Game.player_health, 0)
	await Helpers.wait_seconds(tree, 0.9)
	assert_eq(tree.current_scene.scene_file_path, "res://rooms/d1_entrance.tscn")
	assert_eq(Game.player_health, Game.player_max_health, "respawn restores full health")
	assert_eq(Game.equipped_path, emberseed.resource_path, "equipment is kept")
	assert_eq(Game.arrival_marker, "", "entrance consumes the FromSouth arrival")


func test_overworld_defeat_reloads_the_overworld() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://overworld.tscn")
	assert_not_null(scene)
	var player := scene.get_node("Player") as Player
	Game.respawn_after_defeat(player)
	await Helpers.wait_frames(tree, 3)
	assert_eq(tree.current_scene.scene_file_path, "res://overworld.tscn")
	assert_eq(Game.player_health, Game.player_max_health)


func test_respawn_after_defeat_from_a_dungeon_sets_the_entrance_arrival() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_west_key.tscn")
	var player := scene.get_node("Player") as Player
	Game.damage_player(6)
	Game.respawn_after_defeat(player)
	assert_eq(Game.player_health, Game.player_max_health)
	await Helpers.wait_frames(tree, 3)
	assert_eq(tree.current_scene.scene_file_path, "res://rooms/d1_entrance.tscn")
	var respawned := tree.current_scene.get_node("Player") as Player
	assert_not_null(respawned)
	var marker := tree.current_scene.get_node("FromSouth") as Node2D
	assert_eq(respawned.position, marker.position)
