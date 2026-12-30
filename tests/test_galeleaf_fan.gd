extends "res://tests/assertions.gd"
## Galeleaf Fan gust: push an enemy and ignore targets behind the hero.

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
	assert_true(GaleleafFan.in_gust(Vector2(100, 100), Vector2.RIGHT, Vector2(140, 100), 64.0, 16.0))
	assert_false(GaleleafFan.in_gust(Vector2(100, 100), Vector2.RIGHT, Vector2(60, 100), 64.0, 16.0), "behind the hero is outside")
	assert_false(GaleleafFan.in_gust(Vector2(100, 100), Vector2.RIGHT, Vector2(140, 140), 64.0, 16.0), "off the lane is outside")


func test_gust_pushes_an_enemy_ahead() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_guard_room.tscn")
	assert_not_null(scene)
	var player := scene.get_node_or_null("Player") as Player
	var beetle := scene.get_node_or_null("BeetleA") as Enemy
	if beetle == null:
		for child in scene.get_children():
			if child is Enemy:
				beetle = child as Enemy
				break
	assert_true(player != null and beetle != null, "guard room has a hero and a beetle")
	if player == null or beetle == null:
		return
	player.global_position = Vector2(120, 90)
	player.facing_4 = Vector2.RIGHT
	beetle.global_position = Vector2(150, 90)
	var before := beetle.global_position
	var fan := load("res://items/galeleaf_fan.tres") as ItemData
	player.item_slot = fan
	GaleleafFan.use(player, fan)
	assert_true(beetle.global_position.x > before.x, "gust pushes the beetle forward")
