extends CanvasLayer
## Two-panel pause screen in the classic 16-bit layout (docs/DUNGEON_1.md).
## Left: grid of collected equippable items (select to equip) and the Dungeon
## Items row (Dungeon Map, Wayfinder, Boss Key, small keys).
## Right: the dungeon map from DungeonMapData. Before the Dungeon Map only
## visited rooms show; with it every room shows and the current room blinks;
## with the Wayfinder, unopened chests and the boss room are marked.
## Escape or Start toggles it instantly (U3). Keyboard and pad both work (U2).

const GRID_COLUMNS := 4
const SLOT := 108
const LEFT_PANEL := Rect2(48, 120, 888, 840)
const RIGHT_PANEL := Rect2(984, 120, 888, 840)
const ROOM_SIZE := Vector2(132, 84)
const ROOM_PITCH := Vector2(168, 132)
const PANEL_COLOR := Color(0.1, 0.09, 0.15, 0.96)
const BORDER_COLOR := Color(0.85, 0.72, 0.38)
const TEXT_COLOR := Color(0.96, 0.94, 0.88)
const DIM_TEXT := Color(0.55, 0.52, 0.6)
const SELECT_COLOR := Color(1.0, 0.86, 0.35)
const EQUIPPED_COLOR := Color(0.45, 0.85, 0.55)
const ROOM_SEEN := Color(0.36, 0.42, 0.62)
const ROOM_VISITED := Color(0.62, 0.7, 0.9)
const ROOM_CURRENT := Color(1.0, 0.86, 0.35)
const LINK_COLORS := {
	"open": Color(0.62, 0.7, 0.9),
	"lock": Color(0.95, 0.8, 0.3),
	"fire": Color(0.95, 0.5, 0.2),
	"boss": Color(0.9, 0.25, 0.3),
	"drop": Color(0.7, 0.7, 0.75),
	"whip": Color(0.55, 0.82, 0.48),
}
const MAP_ICON := preload("res://art/dungeon_map.png")
const WAYFINDER_ICON := preload("res://art/wayfinder.png")
const BOSS_KEY_ICON := preload("res://art/boss_key.png")
const KEY_ICON := preload("res://art/small_key.png")
const CHEST_MARK := preload("res://art/ui_chest.png")
const SKULL_MARK := preload("res://art/ui_skull.png")
const SELECT_SFX := preload("res://assets/audio/sfx/sfx_ui_select.ogg")
const CONFIRM_SFX := preload("res://assets/audio/sfx/sfx_ui_confirm.ogg")

var _open: bool = false
var _index: int = 0
## 0 = SAVE, 1 = TITLE. Used when focus is on the command row.
var _command: int = 0
var _on_commands: bool = false
var _save_flash: float = 0.0
var _time: float = 0.0

@onready var _canvas: Control = $Root/Canvas


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_canvas.draw.connect(_draw_screen)


func _process(delta: float) -> void:
	if not _open:
		return
	_time += delta
	if _save_flash > 0.0:
		_save_flash = maxf(_save_flash - delta, 0.0)
	_canvas.queue_redraw()


func is_open() -> bool:
	return _open


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	var debug_tools := get_node_or_null("/root/DebugTools")
	if debug_tools != null and debug_tools.has_method("is_open") and debug_tools.is_open():
		return
	if event.is_action_pressed("pause"):
		if _on_title():
			return
		_set_open(not _open)
		get_viewport().set_input_as_handled()
		return
	if not _open:
		return
	var step := Vector2i.ZERO
	if event.is_action_pressed("move_left") or event.is_action_pressed("item_prev"):
		step = Vector2i.LEFT
	elif event.is_action_pressed("move_right") or event.is_action_pressed("item_next"):
		step = Vector2i.RIGHT
	elif event.is_action_pressed("move_up"):
		step = Vector2i.UP
	elif event.is_action_pressed("move_down"):
		step = Vector2i.DOWN
	if step != Vector2i.ZERO:
		_move(step)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_activate_selected()
		get_viewport().set_input_as_handled()


func _set_open(open: bool) -> void:
	_open = open
	visible = open
	get_tree().paused = open
	if open:
		var equipped := Game.collected_paths.find(Game.equipped_path)
		_index = equipped if equipped >= 0 else 0
		_on_commands = Game.collected_paths.is_empty()
		_command = 0
		_save_flash = 0.0
		_time = 0.0
		_canvas.queue_redraw()


func _move(step: Vector2i) -> void:
	if _on_commands:
		if step.y < 0 and not Game.collected_paths.is_empty():
			_on_commands = false
			Game.play_sfx(SELECT_SFX)
			_canvas.queue_redraw()
			return
		if step.x != 0:
			_command = posmod(_command + step.x, 2)
			Game.play_sfx(SELECT_SFX)
			_canvas.queue_redraw()
		return
	var count := Game.collected_paths.size()
	if count == 0:
		_on_commands = true
		return
	if step.y > 0:
		var next_row := _index + GRID_COLUMNS
		if next_row >= count:
			_on_commands = true
			Game.play_sfx(SELECT_SFX)
			_canvas.queue_redraw()
			return
	var next := _index + step.x + step.y * GRID_COLUMNS
	if step.y != 0 and (next < 0 or next >= count):
		return
	_index = posmod(next, count)
	Game.play_sfx(SELECT_SFX)
	_canvas.queue_redraw()


func _activate_selected() -> void:
	if _on_commands:
		if _command == 0:
			_save_game()
		else:
			_quit_to_title()
		return
	_equip_selected()


func _equip_selected() -> void:
	if Game.collected_paths.is_empty():
		return
	var item := load(Game.collected_paths[_index]) as ItemData
	if item == null:
		return
	Game.equip(item)
	Game.play_sfx(CONFIRM_SFX)
	_canvas.queue_redraw()


func _save_game() -> void:
	if Game.save_current_slot():
		_save_flash = 1.2
		Game.play_sfx(CONFIRM_SFX)
	else:
		Game.play_sfx(preload("res://assets/audio/sfx/sfx_ui_cancel.ogg"))
	_canvas.queue_redraw()


func _quit_to_title() -> void:
	Game.play_sfx(CONFIRM_SFX)
	_set_open(false)
	Game.quit_to_title()


func _on_title() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.scene_file_path.ends_with("title_screen.tscn")


# --- Drawing -----------------------------------------------------------------

func _draw_screen() -> void:
	_canvas.draw_rect(Rect2(Vector2.ZERO, _canvas.size), Color(0, 0, 0, 0.55))
	_draw_panel(LEFT_PANEL, "ITEMS")
	_draw_panel(RIGHT_PANEL, _map_name())
	_draw_items()
	_draw_dungeon_items()
	_draw_map()
	_draw_commands()
	var hint := "START CLOSE"
	if _save_flash > 0.0:
		hint = "SAVED"
	PixelFont.draw_text(_canvas, Vector2(1920 - 48 - PixelFont.text_width(hint), 1008), hint, SELECT_COLOR if _save_flash > 0.0 else DIM_TEXT)


func _draw_panel(rect: Rect2, title: String) -> void:
	_canvas.draw_rect(rect, PANEL_COLOR)
	_canvas.draw_rect(rect, BORDER_COLOR, false, 6.0)
	var x := rect.position.x + (rect.size.x - PixelFont.text_width(title)) / 2.0
	PixelFont.draw_text(_canvas, Vector2(x, rect.position.y + 24), title, BORDER_COLOR)


func _draw_items() -> void:
	var origin := LEFT_PANEL.position + Vector2(228, 96)
	var count := Game.collected_paths.size()
	if count == 0:
		PixelFont.draw_text(_canvas, origin + Vector2(0, 24), "NO ITEMS", DIM_TEXT)
	for i in maxi(count, GRID_COLUMNS * 2):
		var cell := origin + Vector2((i % GRID_COLUMNS) * SLOT, floori(i / float(GRID_COLUMNS)) * SLOT)
		_canvas.draw_rect(Rect2(cell, Vector2(96, 96)), Color(0, 0, 0, 0.35))
		if i >= count:
			continue
		var item := load(Game.collected_paths[i]) as ItemData
		if item != null and item.icon != null:
			_canvas.draw_texture_rect(item.icon, Rect2(cell, Vector2(96, 96)), false)
		if Game.collected_paths[i] == Game.equipped_path:
			_canvas.draw_rect(Rect2(cell - Vector2(6, 6), Vector2(108, 108)), EQUIPPED_COLOR, false, 6.0)
		if i == _index and not _on_commands:
			_canvas.draw_rect(Rect2(cell - Vector2(12, 12), Vector2(120, 120)), SELECT_COLOR, false, 6.0)
	if count > 0:
		var selected := load(Game.collected_paths[clampi(_index, 0, count - 1)]) as ItemData
		if selected != null:
			var item_label := selected.item_name
			var y := LEFT_PANEL.position.y + 96 + ceili(maxi(count, GRID_COLUMNS * 2) / float(GRID_COLUMNS)) * SLOT + 24
			PixelFont.draw_text(_canvas, Vector2(LEFT_PANEL.position.x + (LEFT_PANEL.size.x - PixelFont.text_width(item_label)) / 2.0, y), item_label, TEXT_COLOR)


func _draw_dungeon_items() -> void:
	var y := LEFT_PANEL.end.y - 204
	PixelFont.draw_text(_canvas, Vector2(LEFT_PANEL.position.x + 48, y), "DUNGEON ITEMS", BORDER_COLOR)
	var x := LEFT_PANEL.position.x + 72
	y += 60
	for slot in [[MAP_ICON, Game.has_dungeon_map()], [WAYFINDER_ICON, Game.has_wayfinder()], [BOSS_KEY_ICON, Game.has_boss_key()]]:
		var cell := Rect2(Vector2(x, y), Vector2(96, 96))
		_canvas.draw_rect(cell, Color(0, 0, 0, 0.35))
		if slot[1]:
			_canvas.draw_texture_rect(slot[0], cell, false)
		else:
			_canvas.draw_rect(cell.grow(-3.0), Color(1, 1, 1, 0.15), false, 6.0)
		x += 132
	_canvas.draw_texture_rect(KEY_ICON, Rect2(Vector2(x + 24, y), Vector2(96, 96)), false)
	PixelFont.draw_text(_canvas, Vector2(x + 132, y + 36), "X%d" % Game.get_small_keys(), TEXT_COLOR)


## Top-left pixel of a room cell. North (higher y) is drawn higher up.
func _room_pos(coord: Vector2i, bounds: Rect2i, origin: Vector2) -> Vector2:
	var col := coord.x - bounds.position.x
	var row := (bounds.end.y - 1) - coord.y
	return origin + Vector2(col * ROOM_PITCH.x, row * ROOM_PITCH.y)


func _room_shown(room: Dictionary) -> bool:
	return Game.has_dungeon_map() or Game.is_room_visited(room["id"])


func _draw_map() -> void:
	var bounds: Rect2i = _map_bounds()
	var grid_size := Vector2(bounds.size.x * ROOM_PITCH.x - (ROOM_PITCH.x - ROOM_SIZE.x), bounds.size.y * ROOM_PITCH.y - (ROOM_PITCH.y - ROOM_SIZE.y))
	var origin := Vector2(RIGHT_PANEL.position.x + floorf((RIGHT_PANEL.size.x - grid_size.x) / 2.0), RIGHT_PANEL.position.y + 96)
	var half := ROOM_SIZE / 2.0
	for link in _map_links():
		var a: Dictionary = _map_room_at(link["a"])
		var b: Dictionary = _map_room_at(link["b"])
		if a.is_empty() or b.is_empty() or not _room_shown(a) or not _room_shown(b):
			continue
		var pa := _room_pos(link["a"], bounds, origin) + half
		var pb := _room_pos(link["b"], bounds, origin) + half
		var color: Color = LINK_COLORS.get(link["kind"], Color.WHITE)
		_canvas.draw_line(pa, pb, color, 12.0)
		if link["kind"] != "open":
			_canvas.draw_rect(Rect2((pa + pb) / 2.0 - Vector2(12, 12), Vector2(24, 24)), color)
	var any_shown := false
	for room in _map_rooms():
		if not _room_shown(room):
			continue
		any_shown = true
		var pos := _room_pos(room["coord"], bounds, origin)
		if room.get("upper", false):
			pos += Vector2(18, -18)
		var is_current: bool = room["id"] == Game.current_room_id
		var color := ROOM_VISITED if Game.is_room_visited(room["id"]) else ROOM_SEEN
		if is_current and int(_time * 3.0) % 2 == 0:
			color = ROOM_CURRENT
		_canvas.draw_rect(Rect2(pos, ROOM_SIZE), Color(0.05, 0.05, 0.08))
		_canvas.draw_rect(Rect2(pos + Vector2(6, 6), ROOM_SIZE - Vector2(12, 12)), color)
		if Game.has_wayfinder():
			if not _map_unopened(room).is_empty():
				_canvas.draw_texture_rect(CHEST_MARK, Rect2(pos + Vector2(12, 18), Vector2(48, 48)), false)
			if room.get("boss", false):
				_canvas.draw_texture_rect(SKULL_MARK, Rect2(pos + Vector2(ROOM_SIZE.x - 60, 18), Vector2(48, 48)), false)
	if not any_shown:
		PixelFont.draw_text(_canvas, origin + Vector2(0, 180), "NO MAP YET", DIM_TEXT)
	var here: Dictionary = _map_find(Game.current_room_id)
	var label: String = here.get("name", "") if not here.is_empty() else ""
	if label != "":
		PixelFont.draw_text(_canvas, Vector2(RIGHT_PANEL.position.x + (RIGHT_PANEL.size.x - PixelFont.text_width(label)) / 2.0, RIGHT_PANEL.end.y - 72), label, TEXT_COLOR)


func _in_dungeon2() -> bool:
	return Game.current_dungeon_id == "dungeon_2" or str(Game.current_room_id).begins_with("d2_")


func _in_dungeon3() -> bool:
	return Game.current_dungeon_id == "dungeon_3" or str(Game.current_room_id).begins_with("d3_")


func _map_name() -> String:
	if _in_dungeon3():
		return Dungeon3MapData.DUNGEON_NAME
	return Dungeon2MapData.DUNGEON_NAME if _in_dungeon2() else DungeonMapData.DUNGEON_NAME


func _map_bounds() -> Rect2i:
	if _in_dungeon3():
		return Dungeon3MapData.bounds()
	return Dungeon2MapData.bounds() if _in_dungeon2() else DungeonMapData.bounds()


func _map_links() -> Array:
	if _in_dungeon3():
		return Dungeon3MapData.LINKS
	return Dungeon2MapData.LINKS if _in_dungeon2() else DungeonMapData.LINKS


func _map_rooms() -> Array:
	if _in_dungeon3():
		return Dungeon3MapData.ROOMS
	return Dungeon2MapData.ROOMS if _in_dungeon2() else DungeonMapData.ROOMS


func _map_room_at(coord: Vector2i) -> Dictionary:
	if _in_dungeon3():
		return Dungeon3MapData.room_at(coord)
	return Dungeon2MapData.room_at(coord) if _in_dungeon2() else DungeonMapData.room_at(coord)


func _map_find(room_id: String) -> Dictionary:
	if _in_dungeon3():
		return Dungeon3MapData.find_room(room_id)
	return Dungeon2MapData.find_room(room_id) if _in_dungeon2() else DungeonMapData.find_room(room_id)


func _map_unopened(room: Dictionary) -> PackedStringArray:
	if _in_dungeon3():
		return Dungeon3MapData.unopened_chests(room)
	return Dungeon2MapData.unopened_chests(room) if _in_dungeon2() else DungeonMapData.unopened_chests(room)


func _draw_commands() -> void:
	var labels := ["SAVE", "TITLE"]
	var x := 48.0
	var y := 1008.0
	for i in labels.size():
		var color := SELECT_COLOR if _on_commands and i == _command else TEXT_COLOR
		var prefix := ">" if _on_commands and i == _command else " "
		PixelFont.draw_text(_canvas, Vector2(x, y), prefix + labels[i], color)
		x += 288.0
