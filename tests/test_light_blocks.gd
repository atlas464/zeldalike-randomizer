extends "res://tests/assertions.gd"
## Light blocks slide one tile per push, and floor plates read whether a block sits on them.

const Helpers := preload("res://tests/helpers.gd")


func test_block_slides_one_tile_and_can_be_pushed_back() -> void:
	var block := (load("res://light_block.tscn") as PackedScene).instantiate() as LightBlock
	block.position = Vector2(160, 90)
	tree.root.add_child(block)
	await Helpers.wait_frames(tree)
	assert_true(block.try_push(Vector2.RIGHT))
	assert_eq(block.global_position, Vector2(176, 90))
	assert_true(block.try_push(Vector2.LEFT), "a block can always be pushed back")
	assert_eq(block.global_position, Vector2(160, 90))
	Helpers.free_node(block)


func test_plate_reads_a_block_on_it() -> void:
	var plate := (load("res://floor_plate.tscn") as PackedScene).instantiate() as FloorPlate
	plate.position = Vector2(160, 90)
	tree.root.add_child(plate)
	var block := (load("res://light_block.tscn") as PackedScene).instantiate() as LightBlock
	block.position = Vector2(144, 90)
	tree.root.add_child(block)
	await Helpers.wait_frames(tree)
	plate.refresh()
	assert_false(plate.is_pressed)
	block.try_push(Vector2.RIGHT)
	plate.refresh()
	assert_true(plate.is_pressed, "plate presses when a block sits on it")
	Helpers.free_node(block)
	Helpers.free_node(plate)
