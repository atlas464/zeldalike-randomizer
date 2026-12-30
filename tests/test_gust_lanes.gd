extends "res://tests/assertions.gd"
## Gust lanes push the hero and deal no damage.

const Helpers := preload("res://tests/helpers.gd")


func test_gust_lane_pushes_without_damage() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_entrance.tscn")
	assert_not_null(scene)
	var player := scene.get_node_or_null("Player") as Player
	assert_not_null(player)
	if player == null:
		return
	var lane := (load("res://gust_lane.tscn") as PackedScene).instantiate() as GustLane
	lane.push_dir = Vector2.RIGHT
	lane.size = Vector2(80, 24)
	lane.position = player.global_position
	scene.add_child(lane)
	var health_before := Game.player_health
	var x_before := player.global_position.x
	await Helpers.wait_seconds(tree, 0.25)
	assert_true(player.global_position.x > x_before, "lane pushes the hero along it")
	assert_eq(Game.player_health, health_before, "gust lanes deal no damage")
	Helpers.free_node(lane)
