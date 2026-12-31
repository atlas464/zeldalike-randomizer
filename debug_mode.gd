extends CanvasLayer
## In-game debug panel. F3 toggles a small keyboard-driven overlay for
## infinite health, infinite damage, and live fight parameters.

const PANEL := Rect2(24, 120, 708, 468)
const PANEL_COLOR := Color(0.08, 0.07, 0.12, 0.92)
const BORDER_COLOR := Color(0.85, 0.72, 0.38)
const TEXT_COLOR := Color(0.96, 0.94, 0.88)
const DIM_TEXT := Color(0.55, 0.52, 0.6)
const SELECT_COLOR := Color(1.0, 0.86, 0.35)
const ROW_H := 48
const INFINITE_DAMAGE := 999

enum Row { INF_HEALTH, INF_DAMAGE, WALK, SWORD, BOSS_HP, WINDUP, HITBOX }

var infinite_health: bool = false
var infinite_damage: bool = false
var walk_speed: float = 540.0
var sword_damage: int = 1
var miniboss_max_health: int = 8
var miniboss_windup: float = 1.5
var hitbox_scale: float = 1.0

var _open: bool = false
var _index: int = 0
var _tuned_stalker_id: int = 0
var _applied_boss_hp: int = 8

@onready var _canvas: Control = $Canvas


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 15
	visible = true
	_canvas.draw.connect(_draw_panel)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not DebugFlags.enabled():
		_open = false
		infinite_health = false
		infinite_damage = false


func _process(_delta: float) -> void:
	if not DebugFlags.enabled():
		_open = false
		infinite_health = false
		infinite_damage = false
		if _canvas:
			_canvas.queue_redraw()
		return
	_apply_live()
	if _open:
		_canvas.queue_redraw()
	elif _canvas:
		_canvas.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if not DebugFlags.enabled():
		return
	if event.is_action_pressed("debug_toggle"):
		_open = not _open
		_canvas.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if not _open:
		return
	if event.is_action_pressed("ui_focus_next") or _key(event, KEY_TAB):
		_index = posmod(_index + 1, Row.size())
		get_viewport().set_input_as_handled()
		_canvas.queue_redraw()
		return
	if _key(event, KEY_BRACKETLEFT) or _key(event, KEY_MINUS):
		_nudge(-1)
		get_viewport().set_input_as_handled()
		return
	if _key(event, KEY_BRACKETRIGHT) or _key(event, KEY_EQUAL):
		_nudge(1)
		get_viewport().set_input_as_handled()
		return
	if _key(event, KEY_ENTER) or _key(event, KEY_KP_ENTER):
		_toggle_selected()
		get_viewport().set_input_as_handled()


func _key(event: InputEvent, code: Key) -> bool:
	var key := event as InputEventKey
	return key != null and key.pressed and not key.echo and key.physical_keycode == code


func _nudge(step: int) -> void:
	match _index:
		Row.INF_HEALTH:
			infinite_health = not infinite_health
		Row.INF_DAMAGE:
			infinite_damage = not infinite_damage
		Row.WALK:
			walk_speed = clampf(walk_speed + step * 60.0, 120.0, 1440.0)
		Row.SWORD:
			sword_damage = clampi(sword_damage + step, 1, 20)
		Row.BOSS_HP:
			miniboss_max_health = clampi(miniboss_max_health + step, 1, 40)
		Row.WINDUP:
			miniboss_windup = clampf(miniboss_windup + step * 0.1, 0.2, 4.0)
		Row.HITBOX:
			hitbox_scale = clampf(hitbox_scale + step * 0.1, 0.25, 3.0)
	_apply_live()
	_canvas.queue_redraw()


func _toggle_selected() -> void:
	if _index == Row.INF_HEALTH:
		infinite_health = not infinite_health
	elif _index == Row.INF_DAMAGE:
		infinite_damage = not infinite_damage
	_canvas.queue_redraw()


func _apply_live() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var player := scene.get_node_or_null("Player") as Player
	if player != null:
		player.walk_speed = walk_speed
		player.sword_damage = sword_damage
		player.apply_hitbox_scale(hitbox_scale)
	var stalker := _find_stalker(scene)
	if stalker == null:
		_tuned_stalker_id = 0
		return
	stalker.apply_debug_windup(miniboss_windup)
	stalker.apply_hitbox_scale(hitbox_scale)
	var id := stalker.get_instance_id()
	if id != _tuned_stalker_id or miniboss_max_health != _applied_boss_hp:
		stalker.apply_debug_max_health(miniboss_max_health)
		_tuned_stalker_id = id
		_applied_boss_hp = miniboss_max_health


func _find_stalker(root: Node) -> BrambleStalker:
	if root is BrambleStalker:
		return root as BrambleStalker
	for child in root.get_children():
		var found := _find_stalker(child)
		if found != null:
			return found
	return null


func _draw_panel() -> void:
	if not _open:
		return
	_canvas.draw_rect(PANEL, PANEL_COLOR)
	_canvas.draw_rect(PANEL, BORDER_COLOR, false, 6.0)
	PixelFont.draw_text(_canvas, PANEL.position + Vector2(24, 18), "DEBUG F3", BORDER_COLOR)
	var labels := [
		"INF HP  %s" % ("ON" if infinite_health else "OFF"),
		"INF DMG %s" % ("ON" if infinite_damage else "OFF"),
		"WALK    %d" % int(walk_speed),
		"SWORD   %d" % sword_damage,
		"BOSS HP %d" % miniboss_max_health,
		"WINDUP  %.1f" % miniboss_windup,
		"HITBOX  %.1f" % hitbox_scale,
	]
	for i in labels.size():
		var y := PANEL.position.y + 72 + i * ROW_H
		var color := SELECT_COLOR if i == _index else TEXT_COLOR
		var prefix := ">" if i == _index else " "
		PixelFont.draw_text(_canvas, Vector2(PANEL.position.x + 24, y), prefix + labels[i], color)
	PixelFont.draw_text(_canvas, Vector2(PANEL.position.x + 24, PANEL.end.y - 48), "TAB [ ] ENT", DIM_TEXT)
