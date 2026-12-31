extends "res://tests/assertions.gd"
## Galeleaf Fan gust: cone coverage and table flags.

const Helpers := preload("res://tests/helpers.gd")


func test_fan_item_is_a_table_entry() -> void:
	var fan := load("res://items/galeleaf_fan.tres") as ItemData
	assert_not_null(fan, "Galeleaf Fan item exists")
	if fan == null:
		return
	assert_true(fan.galeleaf_fan, "fan flag is set")
	assert_eq(fan.dungeon_id, "dungeon_3")
	assert_true(fan.equippable)


func test_gust_cone_covers_the_facing_lane() -> void:
	assert_true(GaleleafFan.in_gust(Vector2(600, 600), Vector2.RIGHT, Vector2(840, 600), 384.0, 96.0))
	assert_false(GaleleafFan.in_gust(Vector2(600, 600), Vector2.RIGHT, Vector2(360, 600), 384.0, 96.0), "behind the hero is outside")
	assert_false(GaleleafFan.in_gust(Vector2(600, 600), Vector2.RIGHT, Vector2(840, 840), 384.0, 96.0), "off the lane is outside")


func test_gust_pushes_an_enemy_ahead() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_west_key.tscn")
	assert_not_null(scene)
	var player := scene.get_node_or_null("Player") as Player
	var beetle: Enemy = null
	if scene != null:
		for child in scene.get_children():
			if child is Enemy:
				beetle = child
				break
	assert_true(player != null and beetle != null, "west key room has a player and an enemy")
	if player == null or beetle == null:
		return
	player.global_position = beetle.global_position + Vector2(-144, 0)
	player.facing_4 = Vector2.RIGHT
	var before := beetle.global_position
	GaleleafFan.use(player, load("res://items/galeleaf_fan.tres") as ItemData)
	assert_true(beetle.global_position.x > before.x, "gust pushes the enemy forward")
