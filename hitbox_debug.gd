extends Node
## Debug-only hitbox viewer (docs/HITBOXES.md, art handoff). F4 cycles:
## off -> live collision shapes -> live shapes + previous boxes (before the fixes) from
## data/hitboxes.json. Draws nothing and ignores F4 unless debug tools are
## enabled (DebugFlags). It never changes gameplay.

enum Mode { OFF, LIVE, LIVE_AND_PROPOSED }

const DATA_PATH := "res://data/hitboxes.json"
const TOGGLE_KEY := KEY_F4

var mode: Mode = Mode.OFF

var _layer: CanvasLayer
var _canvas: Node2D
var _label: Label
var _data: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_layer = CanvasLayer.new()
	_layer.layer = 40
	add_child(_layer)
	_canvas = Node2D.new()
	_canvas.draw.connect(_draw_boxes)
	_layer.add_child(_canvas)
	_label = Label.new()
	_label.position = Vector2(24, 1030)
	_label.add_theme_font_size_override("font_size", 24)
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 6)
	_layer.add_child(_label)
	_layer.visible = false
	_load_data()


func _load_data() -> void:
	if not FileAccess.file_exists(DATA_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	if typeof(parsed) == TYPE_DICTIONARY:
		_data = parsed


func _unhandled_input(event: InputEvent) -> void:
	if not DebugFlags.enabled():
		return
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or key.physical_keycode != TOGGLE_KEY:
		return
	mode = ((mode + 1) % Mode.size()) as Mode
	_layer.visible = mode != Mode.OFF
	get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if mode == Mode.OFF:
		return
	if not DebugFlags.enabled():
		mode = Mode.OFF
		_layer.visible = false
		return
	_canvas.queue_redraw()
	_label.text = "HITBOX VIEW (F4): %s" % ("live shapes" if mode == Mode.LIVE else "live shapes + previous boxes, dashed (before the fixes)")


func _colour_for(shape_node: CollisionShape2D, owner: CollisionObject2D) -> Color:
	var parent_name := String(shape_node.get_parent().name)
	if parent_name in ["ContactDamage", "ThornRing", "AttackHitbox"]:
		return Color(1.0, 0.15, 0.15)
	if parent_name == "Hurtbox":
		return Color(1.0, 0.85, 0.1)
	if parent_name == "Hitbox" or (owner.collision_layer & 8) != 0:
		return Color(1.0, 0.2, 0.9)
	if owner is Area2D:
		return Color(0.2, 1.0, 0.4)
	return Color(0.2, 0.6, 1.0)


func _collect(n: Node, out: Array) -> void:
	if n is CollisionShape2D:
		out.append(n)
	for c in n.get_children():
		_collect(c, out)


func _owner_of(shape_node: CollisionShape2D) -> CollisionObject2D:
	var p := shape_node.get_parent()
	while p != null and not (p is CollisionObject2D):
		p = p.get_parent()
	return p as CollisionObject2D


func _draw_boxes() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var shapes: Array = []
	_collect(scene, shapes)
	var to_canvas := _canvas.get_global_transform().affine_inverse()
	for s: CollisionShape2D in shapes:
		if s.shape == null:
			continue
		var owner := _owner_of(s)
		if owner == null:
			continue
		var col := _colour_for(s, owner)
		# Disabled shapes (an idle sword hitbox) are drawn faint.
		if s.disabled:
			col.a = 0.25
		var xf := to_canvas * s.global_transform
		if s.shape is RectangleShape2D:
			var half := (s.shape as RectangleShape2D).size * 0.5
			var pts := PackedVector2Array([Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y), Vector2(-half.x, -half.y)])
			for i in pts.size():
				pts[i] = xf * pts[i]
			var fill := col
			fill.a *= 0.18
			draw_poly_fill(pts, fill)
			_canvas.draw_polyline(pts, col, 3.0)
		elif s.shape is CircleShape2D:
			var r := (s.shape as CircleShape2D).radius * xf.get_scale().x
			_canvas.draw_arc(xf.origin, r, 0.0, TAU, 48, col, 3.0)
		elif s.shape is CapsuleShape2D:
			var cap := s.shape as CapsuleShape2D
			_canvas.draw_arc(xf.origin, cap.radius * xf.get_scale().x, 0.0, TAU, 32, col, 3.0)
	if mode == Mode.LIVE_AND_PROPOSED:
		_draw_previous(scene, to_canvas)


func draw_poly_fill(pts: PackedVector2Array, fill: Color) -> void:
	var p := pts.duplicate()
	p.remove_at(p.size() - 1)
	_canvas.draw_colored_polygon(p, fill)


func _draw_previous(scene: Node, to_canvas: Transform2D) -> void:
	var player := scene.get_node_or_null("Player") as Player
	if player == null or _data.is_empty():
		return
	var hero: Dictionary = (_data.get("owners", {}) as Dictionary).get("hero", {})
	var proposed: Dictionary = hero.get("previous", {})
	var origin := to_canvas * player.global_position
	_dashed_box(origin, proposed.get("body", {}), Color(0.0, 1.0, 1.0))
	var prev_hurt: Variant = proposed.get("hurtbox")
	if typeof(prev_hurt) == TYPE_DICTIONARY:
		_dashed_box(origin, prev_hurt, Color(1.0, 0.85, 0.1))
	if player.state == Player.State.ATTACK and bool(player.get("use_hero_v2")):
		var dir := "down"
		if player.facing_4 == Vector2.UP:
			dir = "up"
		elif player.facing_4 == Vector2.LEFT:
			dir = "left"
		elif player.facing_4 == Vector2.RIGHT:
			dir = "right"
		var anims: Dictionary = hero.get("animations", {})
		var anim: Dictionary = anims.get("slash_%s" % dir, {})
		if anim.has("mirror_of"):
			anim = anims.get(anim["mirror_of"], {})
		var sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		var frame := sprite.frame if sprite != null else 0
		var prev: Dictionary = anim.get("previous", {})
		if sprite != null and frame in prev.get("active_frames", []) and typeof(prev.get("attack")) == TYPE_DICTIONARY:
			var box: Dictionary = (prev["attack"] as Dictionary).duplicate()
			if dir == "left":
				var off: Array = box["offset"]
				box["offset"] = [-float(off[0]), float(off[1])]
			_dashed_box(origin, box, Color(0.0, 1.0, 1.0))


func _dashed_box(origin: Vector2, box: Dictionary, col: Color) -> void:
	if box.is_empty() or typeof(box.get("size")) != TYPE_ARRAY:
		return
	var size: Array = box["size"]
	var off: Array = box["offset"]
	var half := Vector2(float(size[0]), float(size[1])) * 0.5
	var c := origin + Vector2(float(off[0]), float(off[1]))
	var pts := [c + Vector2(-half.x, -half.y), c + Vector2(half.x, -half.y), c + Vector2(half.x, half.y), c + Vector2(-half.x, half.y)]
	for i in 4:
		_canvas.draw_dashed_line(pts[i], pts[(i + 1) % 4], col, 3.0, 10.0)
