extends Control
## Boot screen. Continue, New Game, and Load Game, with slot selection.
## Drawn with the same pixel font and palette as the pause menu (U1).
## Keyboard and controller both work (U2). Title music is started by Game.

const PANEL_COLOR := Color(0.1, 0.09, 0.15, 0.96)
const BORDER_COLOR := Color(0.85, 0.72, 0.38)
const TEXT_COLOR := Color(0.96, 0.94, 0.88)
const DIM_TEXT := Color(0.55, 0.52, 0.6)
const SELECT_COLOR := Color(1.0, 0.86, 0.35)
const BAD_COLOR := Color(0.9, 0.35, 0.35)
const SELECT_SFX := preload("res://assets/audio/sfx/sfx_ui_select.ogg")
const CONFIRM_SFX := preload("res://assets/audio/sfx/sfx_ui_confirm.ogg")
const DENIED_SFX := preload("res://assets/audio/sfx/sfx_ui_cancel.ogg")

enum Screen { MAIN, NEW_SLOT, LOAD_SLOT, CONFIRM }

var _screen: Screen = Screen.MAIN
var _index: int = 0
var _pending_slot: int = -1
var _busy: bool = false

@onready var _canvas: Control = $Canvas


func _ready() -> void:
	_canvas.draw.connect(_draw_screen)
	_index = _first_main_index()
	_canvas.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if _busy or event.is_echo():
		return
	if event.is_action_pressed("move_up"):
		_move(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_down"):
		_move(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_confirm()
		if is_inside_tree() and get_viewport() != null:
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause") or event.is_action_pressed("use_item"):
		_back()
		get_viewport().set_input_as_handled()


func _move(step: int) -> void:
	var count := _row_count()
	if count <= 0:
		return
	_index = posmod(_index + step, count)
	Game.play_sfx(SELECT_SFX)
	_canvas.queue_redraw()


func _confirm() -> void:
	match _screen:
		Screen.MAIN:
			_confirm_main()
		Screen.NEW_SLOT:
			_confirm_new_slot()
		Screen.LOAD_SLOT:
			_confirm_load_slot()
		Screen.CONFIRM:
			_confirm_overwrite()


func _back() -> void:
	if _screen == Screen.MAIN:
		return
	_screen = Screen.MAIN
	_index = _first_main_index()
	_pending_slot = -1
	Game.play_sfx(DENIED_SFX)
	_canvas.queue_redraw()


func _confirm_main() -> void:
	var row := _main_rows()[_index]
	match row:
		"CONTINUE":
			if not Game.has_continue():
				Game.play_sfx(DENIED_SFX)
				return
			_start_load(Game.continue_slot())
		"NEW GAME":
			_screen = Screen.NEW_SLOT
			_index = 0
			Game.play_sfx(CONFIRM_SFX)
			_canvas.queue_redraw()
		"LOAD GAME":
			if not Game.saves().has_any_ok_slot() and not _has_any_file():
				Game.play_sfx(DENIED_SFX)
				return
			_screen = Screen.LOAD_SLOT
			_index = 0
			Game.play_sfx(CONFIRM_SFX)
			_canvas.queue_redraw()


func _confirm_new_slot() -> void:
	if _index >= SaveData.SLOT_COUNT:
		_back()
		return
	var status := Game.saves().slot_status(_index)
	if status == SaveData.Status.MISSING:
		_start_new(_index)
		return
	_pending_slot = _index
	_screen = Screen.CONFIRM
	_index = 0
	Game.play_sfx(CONFIRM_SFX)
	_canvas.queue_redraw()


func _confirm_load_slot() -> void:
	if _index >= SaveData.SLOT_COUNT:
		_back()
		return
	var status := Game.saves().slot_status(_index)
	if status != SaveData.Status.OK:
		Game.play_sfx(DENIED_SFX)
		return
	_start_load(_index)


func _confirm_overwrite() -> void:
	if _index == 0:
		_screen = Screen.NEW_SLOT
		_index = _pending_slot
		_pending_slot = -1
		Game.play_sfx(DENIED_SFX)
		_canvas.queue_redraw()
		return
	_start_new(_pending_slot)


func _start_new(slot: int) -> void:
	if _busy:
		return
	_busy = true
	if not Game.begin_new_game(slot):
		_busy = false
		Game.play_sfx(DENIED_SFX)
		return
	Game.play_sfx(CONFIRM_SFX)
	get_tree().change_scene_to_file(Game.START_SCENE)


func _start_load(slot: int) -> void:
	if _busy:
		return
	_busy = true
	var path := Game.begin_load_game(slot)
	if path == "":
		_busy = false
		Game.play_sfx(DENIED_SFX)
		_canvas.queue_redraw()
		return
	Game.play_sfx(CONFIRM_SFX)
	get_tree().change_scene_to_file(path)


func _first_main_index() -> int:
	return 0 if Game.has_continue() else 1


func _main_rows() -> PackedStringArray:
	return PackedStringArray(["CONTINUE", "NEW GAME", "LOAD GAME"])


func _row_count() -> int:
	match _screen:
		Screen.MAIN:
			return 3
		Screen.NEW_SLOT, Screen.LOAD_SLOT:
			return SaveData.SLOT_COUNT + 1
		Screen.CONFIRM:
			return 2
	return 0


func _has_any_file() -> bool:
	for slot in SaveData.SLOT_COUNT:
		if Game.saves().slot_status(slot) != SaveData.Status.MISSING:
			return true
	return false


func _slot_label(slot: int) -> String:
	var result := Game.saves().read_slot(slot)
	var status := int(result["status"])
	if status == SaveData.Status.MISSING:
		return "FILE %d  EMPTY" % (slot + 1)
	if status == SaveData.Status.CORRUPT:
		return "FILE %d  BAD FILE" % (slot + 1)
	var data: Dictionary = result["data"]
	var hearts := int(data.get("player_health", 0))
	var keys := 0
	var key_map: Dictionary = data.get("small_keys_by_dungeon", {})
	for value in key_map.values():
		keys += int(value)
	return "FILE %d  HP %d  KEY %d" % [slot + 1, hearts, keys]


func _draw_screen() -> void:
	_canvas.draw_rect(Rect2(Vector2.ZERO, _canvas.size), Color(0.07, 0.07, 0.1, 1))
	var title := "ZELDALIKE"
	var view_w := _canvas.size.x
	PixelFont.draw_text(_canvas, Vector2((view_w - PixelFont.text_width(title, 12)) / 2.0, 108), title, BORDER_COLOR, 12)
	match _screen:
		Screen.MAIN:
			_draw_main()
		Screen.NEW_SLOT:
			_draw_slots("NEW GAME")
		Screen.LOAD_SLOT:
			_draw_slots("LOAD GAME")
		Screen.CONFIRM:
			_draw_confirm()
	var hint := "ARROWS SELECT  A OK  B BACK"
	PixelFont.draw_text(_canvas, Vector2((view_w - PixelFont.text_width(hint)) / 2.0, 1008), hint, DIM_TEXT)


func _draw_main() -> void:
	var rows := _main_rows()
	for i in rows.size():
		var enabled := true
		if rows[i] == "CONTINUE" and not Game.has_continue():
			enabled = false
		if rows[i] == "LOAD GAME" and not _has_any_file():
			enabled = false
		_draw_row(i, rows[i], enabled, 432)


func _draw_slots(heading: String) -> void:
	PixelFont.draw_text(_canvas, Vector2((_canvas.size.x - PixelFont.text_width(heading)) / 2.0, 312), heading, BORDER_COLOR)
	for slot in SaveData.SLOT_COUNT:
		var status := Game.saves().slot_status(slot)
		var enabled := true
		if _screen == Screen.LOAD_SLOT and status != SaveData.Status.OK:
			enabled = false
		var color_override := BAD_COLOR if status == SaveData.Status.CORRUPT else Color(0, 0, 0, 0)
		_draw_row(slot, _slot_label(slot), enabled, 408, color_override)
	_draw_row(SaveData.SLOT_COUNT, "BACK", true, 408)


func _draw_confirm() -> void:
	var heading := "OVERWRITE FILE %d?" % (_pending_slot + 1)
	if Game.saves().slot_status(_pending_slot) == SaveData.Status.CORRUPT:
		heading = "REPLACE BAD FILE %d?" % (_pending_slot + 1)
	PixelFont.draw_text(_canvas, Vector2((_canvas.size.x - PixelFont.text_width(heading)) / 2.0, 360), heading, BORDER_COLOR)
	_draw_row(0, "NO", true, 480)
	_draw_row(1, "YES", true, 480)


func _draw_row(i: int, text: String, enabled: bool, top: float, override: Color = Color(0, 0, 0, 0)) -> void:
	var y := top + i * 84
	var color := TEXT_COLOR if enabled else DIM_TEXT
	if override.a > 0.0:
		color = override if enabled or _screen == Screen.LOAD_SLOT else override
	if i == _index:
		color = SELECT_COLOR if enabled else DIM_TEXT
		PixelFont.draw_text(_canvas, Vector2(528, y), ">", color)
	PixelFont.draw_text(_canvas, Vector2(600, y), text, color)
