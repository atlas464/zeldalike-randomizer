extends "res://tests/assertions.gd"
## Persistent braziers stay lit. A lit gate opens only when every linked
## brazier is lit at the same time, then stays open. Dungeon 1 Brazier Hall
## uses timed braziers; the opened gate stays open after they go out.

const Helpers := preload("res://tests/helpers.gd")


func test_persistent_brazier_saves_and_restores_lit_state() -> void:
	var brazier: Brazier = await Helpers.spawn_brazier(tree, "test_brazier", true)
	assert_false(brazier.is_lit)
	brazier.ignite()
	assert_true(brazier.is_lit)
	assert_true(Game.has_flag("test_brazier"))
	Helpers.free_node(brazier)
	await Helpers.wait_frames(tree)
	var again: Brazier = await Helpers.spawn_brazier(tree, "test_brazier", true)
	assert_true(again.is_lit, "persistent brazier starts lit from its flag")
	again.extinguish()
	assert_false(again.is_lit)
	assert_false(Game.has_flag("test_brazier"))
	Helpers.free_node(again)


func test_timed_brazier_does_not_save_and_goes_out() -> void:
	var brazier: Brazier = await Helpers.spawn_brazier(tree, "test_timed_brazier", false, 0.2)
	brazier.ignite()
	assert_true(brazier.is_lit)
	assert_false(Game.has_flag("test_timed_brazier"), "timed braziers are never saved")
	await Helpers.wait_seconds(tree, 0.35)
	assert_false(brazier.is_lit, "timed brazier goes out")
	Helpers.free_node(brazier)


func test_lit_gate_opens_only_when_every_brazier_is_lit() -> void:
	var host := Node2D.new()
	host.name = "GateHost"
	tree.root.add_child(host)
	var a := Helpers.packed("res://brazier.tscn").instantiate() as Brazier
	a.name = "BrazierA"
	a.persistent = false
	host.add_child(a)
	var b := Helpers.packed("res://brazier.tscn").instantiate() as Brazier
	b.name = "BrazierB"
	b.persistent = false
	host.add_child(b)
	var gate := Helpers.packed("res://lit_gate.tscn").instantiate() as LitGate
	gate.name = "Gate"
	gate.flag_id = "test_lit_gate"
	gate.braziers = [NodePath("../BrazierA"), NodePath("../BrazierB")]
	host.add_child(gate)
	await Helpers.wait_frames(tree)
	assert_false(gate.is_open)
	assert_false(gate.has_method("ignite"), "a fire shot does not open the gate itself")
	a.ignite()
	await Helpers.wait_frames(tree)
	assert_false(gate.is_open, "one lit brazier is not enough")
	b.ignite()
	await Helpers.wait_frames(tree)
	assert_true(gate.is_open)
	assert_true(Game.has_flag("test_lit_gate"))
	Helpers.free_node(host)


func test_opened_lit_gate_stays_open_after_reload() -> void:
	Game.set_flag("test_lit_gate_reload")
	var gate: LitGate = await Helpers.spawn_gate(tree, "test_lit_gate_reload")
	assert_true(gate.is_open)
	assert_false(gate.visible)
	Helpers.free_node(gate)


func test_brazier_hall_gate_opens_when_all_three_braziers_are_lit() -> void:
	var scene: Node = await Helpers.load_scene(tree, "res://rooms/d1_brazier_hall.tscn")
	assert_not_null(scene)
	var gate := scene.get_node("NorthGate") as LitGate
	var a := scene.get_node("BrazierA") as Brazier
	var b := scene.get_node("BrazierB") as Brazier
	var c := scene.get_node("BrazierC") as Brazier
	assert_false(a.persistent)
	assert_true(a.timer_seconds > 0.0, "Brazier Hall uses timed braziers")
	assert_false(gate.is_open)
	a.ignite()
	b.ignite()
	await Helpers.wait_frames(tree)
	assert_false(gate.is_open, "two of three braziers leave the gate shut")
	c.ignite()
	await Helpers.wait_frames(tree)
	assert_true(gate.is_open)
	assert_true(Game.has_flag("d1_brazier_hall_gate"))
	scene = await Helpers.load_scene(tree, "res://rooms/d1_entrance.tscn")
	scene = await Helpers.load_scene(tree, "res://rooms/d1_brazier_hall.tscn")
	gate = scene.get_node("NorthGate") as LitGate
	assert_true(gate.is_open, "opened gate stays open even after the timed braziers go out")
