extends CanvasLayer
## Dev-only debug menu: warp, item grants, persistent flags, and play cheats.
## Opens with F1, backtick, or the controller combo LB+RB+Start. Keyboard and
## pad both work (U2). Drawn with the pixel font and the HUD palette (U1).
## Available only when DebugFlags.enabled() is true.

const SELECT_SFX := preload("res://assets/audio/sfx/sfx_ui_select.ogg")
const CONFIRM_SFX := preload("res://assets/audio/sfx/sfx_ui_confirm.ogg")
const CANCEL_SFX := preload("res://assets/audio/sfx/sfx_ui_cancel.ogg")

const PANEL := Rect2(24, 108, 1872, 948)
const PANEL_COLOR := Color(0.1, 0.09, 0.15, 0.96)
const BORDER_COLOR := Color(0.85, 0.72, 0.38)
const TEXT_COLOR := Color(0.96, 0.94, 0.88)
const DIM_TEXT := Color(0.55, 0.52, 0.6)
const SELECT_COLOR := Color(1.0, 0.86, 0.35)
const OVERLAY_COLOR := Color(1.0, 0.86, 0.35)
const ROW_H := 48
const VISIBLE_ROWS := 14
const TABS: PackedStringArray = ["WARP", "ITEMS", "FLAGS", "TOOLS"]

## Shoulder buttons and Start, matching project.godot's pad map.
const PAD_LB := 9
const PAD_RB := 10
const PAD_START := 6

var invincible: bool = false
var noclip: bool = false
var one_hit_kill: bool = false
var reveal_checks: bool = false

var _open: bool = false
var _tab: int = 0
var _index: int = 0
var _scroll: int = 0
var _rows: Array[Dictionary] = []
var _saved_mask: int = -1
var _paused_for_menu: bool = false

@onready var _canvas: Control = $Canvas


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 18
	visible = true
	_canvas.draw.connect(_draw_all)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not DebugFlags.enabled():
		_reset_cheats()


func is_open() -> bool:
	return _open and DebugFlags.enabled()


func is_enabled() -> bool:
	return DebugFlags.enabled()


## Used by tests and the hotkey. Returns false when the flag is off.
func try_toggle() -> bool:
	if not DebugFlags.enabled():
		_set_open(false)
		return false
	_set_open(not _open)
	return _open


func warp_to(scene_path: String, marker: String = "") -> bool:
	if not DebugFlags.enabled():
		return false
	_set_open(false)
	return DebugCatalog.warp_to(get_tree(), scene_path, marker)


func grant_item(item: ItemData) -> void:
	if DebugFlags.enabled():
		DebugCatalog.grant_item(item)


func revoke_item(item: ItemData) -> void:
	if DebugFlags.enabled():
		DebugCatalog.revoke_item(item)


func reset_for_tests() -> void:
	_reset_cheats()
	_set_open(false)
	DebugFlags.clear_override()


func _process(_delta: float) -> void:
	if not DebugFlags.enabled():
		if _open:
			_set_open(false)
		_reset_cheats()
		_apply_cheats()
		_canvas.queue_redraw()
		return
	_apply_cheats()
	_canvas.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if not DebugFlags.enabled():
		return
	if _wants_toggle(event):
		try_toggle()
		get_viewport().set_input_as_handled()
		return
	if not _open:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		_set_open(false)
		Game.play_sfx(CANCEL_SFX)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("item_prev"):
		_cycle_tab(-1)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("item_next"):
		_cycle_tab(1)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("move_up"):
		_move(-1)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("move_down"):
		_move(1)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("move_left"):
		_nudge(-1)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("move_right"):
		_nudge(1)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_activate()
		get_viewport().set_input_as_handled()


func _wants_toggle(event: InputEvent) -> bool:
	if event.is_action_pressed("debug_menu"):
		return true
	var pad := event as InputEventJoypadButton
	if pad != null and pad.pressed and pad.button_index == PAD_START:
		return Input.is_joy_button_pressed(pad.device, PAD_LB) and Input.is_joy_button_pressed(pad.device, PAD_RB)
	return false


func _set_open(open: bool) -> void:
	if open and not DebugFlags.enabled():
		open = false
	var pause_menu := get_node_or_null("/root/PauseMenu")
	if open and pause_menu != null and pause_menu.has_method("is_open") and pause_menu.is_open():
		pause_menu._set_open(false)
	_open = open
	if _open:
		_rebuild_rows()
		_index = _first_selectable()
		_scroll = 0
		_clamp_selection()
		if not get_tree().paused:
			get_tree().paused = true
			_paused_for_menu = true
		Game.play_sfx(CONFIRM_SFX)
	else:
		if _paused_for_menu:
			get_tree().paused = false
			_paused_for_menu = false
	_canvas.queue_redraw()


func _cycle_tab(step: int) -> void:
	_tab = posmod(_tab + step, TABS.size())
	_rebuild_rows()
	_index = _first_selectable()
	_scroll = 0
	_clamp_selection()
	Game.play_sfx(SELECT_SFX)


func _move(step: int) -> void:
	if _rows.is_empty():
		return
	var next := _index
	for _i in _rows.size():
		next = posmod(next + step, _rows.size())
		if bool(_rows[next].get("selectable", true)):
			_index = next
			_clamp_selection()
			Game.play_sfx(SELECT_SFX)
			return


func _nudge(step: int) -> void:
	if _index < 0 or _index >= _rows.size():
		return
	var row: Dictionary = _rows[_index]
	var kind := str(row.get("kind", ""))
	match kind:
		"warp":
			_cycle_spawn(row, step)
		"keys":
			var dungeon_id := str(row.get("dungeon_id", ""))
			DebugCatalog.set_small_keys(dungeon_id, Game.get_small_keys(dungeon_id) + step)
		"max_health":
			DebugCatalog.set_max_health(Game.player_max_health + step * 2)
		"currency":
			DebugCatalog.set_currency(Game.currency + step * 10)
		"item":
			var item := row.get("item") as ItemData
			if item != null and item.is_small_key:
				var id := item.dungeon_id
				DebugCatalog.set_small_keys(id, Game.get_small_keys(id) + step)
			else:
				_activate()
				return
		_:
			_activate()
			return
	_rebuild_rows()
	Game.play_sfx(SELECT_SFX)


func _activate() -> void:
	if _index < 0 or _index >= _rows.size():
		return
	var row: Dictionary = _rows[_index]
	var kind := str(row.get("kind", ""))
	match kind:
		"warp":
			Game.play_sfx(CONFIRM_SFX)
			warp_to(str(row.get("path", "")), str(row.get("spawn", "")))
			return
		"item":
			DebugCatalog.toggle_item(row.get("item") as ItemData)
		"keys":
			var dungeon_id := str(row.get("dungeon_id", ""))
			DebugCatalog.set_small_keys(dungeon_id, Game.get_small_keys(dungeon_id) + 1)
		"map":
			DebugCatalog.toggle_dungeon_map(str(row.get("dungeon_id", "")))
		"wayfinder":
			DebugCatalog.toggle_wayfinder(str(row.get("dungeon_id", "")))
		"boss_key":
			DebugCatalog.toggle_boss_key(str(row.get("dungeon_id", "")))
		"max_health":
			DebugCatalog.set_max_health(Game.player_max_health + 2)
		"refill":
			DebugCatalog.refill_health()
		"currency":
			DebugCatalog.set_currency(Game.currency + 10)
		"flag":
			var entry: Dictionary = row.get("entry", {})
			DebugCatalog.set_flag_on(entry, not DebugCatalog.flag_is_on(entry))
			_reload_current_room()
			return
		"invincible":
			invincible = not invincible
			_set_debug_mode_flag("infinite_health", invincible)
		"noclip":
			noclip = not noclip
		"one_hit":
			one_hit_kill = not one_hit_kill
			_set_debug_mode_flag("infinite_damage", one_hit_kill)
		"reveal":
			reveal_checks = not reveal_checks
		_:
			return
	_rebuild_rows()
	Game.play_sfx(CONFIRM_SFX)


func _cycle_spawn(row: Dictionary, step: int) -> void:
	var spawns: PackedStringArray = row.get("spawns", PackedStringArray())
	if spawns.is_empty():
		return
	var current := str(row.get("spawn", ""))
	var at := 0
	for i in spawns.size():
		if spawns[i] == current:
			at = i
			break
	row["spawn"] = spawns[posmod(at + step, spawns.size())]
	_rows[_index] = row
	Game.play_sfx(SELECT_SFX)


func _rebuild_rows() -> void:
	_rows.clear()
	match _tab:
		0:
			_build_warp_rows()
		1:
			_build_item_rows()
		2:
			_build_flag_rows()
		_:
			_build_tool_rows()
	_clamp_selection()


func _build_warp_rows() -> void:
	var rooms := DebugCatalog.discover_rooms()
	var groups: Dictionary = {}
	var order: PackedStringArray = PackedStringArray()
	for room in rooms:
		var group := str(room.get("group", "dungeon_1"))
		if not groups.has(group):
			groups[group] = []
			order.append(group)
	order.sort()
	# Keep overworld first when present.
	if order.has("overworld"):
		var next: PackedStringArray = ["overworld"]
		for group in order:
			if group != "overworld":
				next.append(group)
		order = next
	for room in rooms:
		groups[str(room.get("group", "dungeon_1"))].append(room)
	for group in order:
		_rows.append({"kind": "header", "label": str(group).to_upper(), "selectable": false})
		var list: Array = groups[group]
		list.sort_custom(func(a, b): return str(a.get("room_id", "")) < str(b.get("room_id", "")))
		for room in list:
			var spawns: PackedStringArray = room.get("spawns", PackedStringArray())
			_rows.append({
				"kind": "warp",
				"label": str(room.get("room_id", "")),
				"path": str(room.get("path", "")),
				"spawns": spawns,
				"spawn": DebugCatalog.default_spawn(spawns),
				"selectable": true,
			})


func _build_item_rows() -> void:
	_rows.append({"kind": "header", "label": "ITEM TABLE", "selectable": false})
	for item in DebugCatalog.load_items():
		_rows.append({
			"kind": "item",
			"item": item,
			"label": item.item_name,
			"selectable": true,
		})
	_rows.append({"kind": "header", "label": "DUNGEON ITEMS", "selectable": false})
	for dungeon_id in DebugCatalog.dungeon_ids():
		_rows.append({"kind": "keys", "dungeon_id": dungeon_id, "selectable": true})
		_rows.append({"kind": "map", "dungeon_id": dungeon_id, "selectable": true})
		_rows.append({"kind": "wayfinder", "dungeon_id": dungeon_id, "selectable": true})
		_rows.append({"kind": "boss_key", "dungeon_id": dungeon_id, "selectable": true})
	_rows.append({"kind": "header", "label": "STATS", "selectable": false})
	_rows.append({"kind": "max_health", "selectable": true})
	_rows.append({"kind": "refill", "selectable": true})
	_rows.append({"kind": "currency", "selectable": true})


func _build_flag_rows() -> void:
	for entry in DebugCatalog.discover_flags():
		_rows.append({"kind": "flag", "entry": entry, "selectable": true})


func _build_tool_rows() -> void:
	_rows.append({"kind": "invincible", "selectable": true})
	_rows.append({"kind": "noclip", "selectable": true})
	_rows.append({"kind": "one_hit", "selectable": true})
	_rows.append({"kind": "reveal", "selectable": true})


func _row_label(row: Dictionary) -> String:
	var kind := str(row.get("kind", ""))
	match kind:
		"header":
			return str(row.get("label", ""))
		"warp":
			var spawn := str(row.get("spawn", ""))
			if spawn == "":
				return str(row.get("label", ""))
			return "%s  %s" % [str(row.get("label", "")), spawn.to_upper()]
		"item":
			var item := row.get("item") as ItemData
			if item == null:
				return "?"
			if item.is_small_key:
				return "%s %s X%d" % [item.item_name, item.dungeon_id, Game.get_small_keys(item.dungeon_id)]
			var owned := "ON" if DebugCatalog.item_owned(item) else "OFF"
			return "%s  %s" % [item.item_name, owned]
		"keys":
			var dungeon_id := str(row.get("dungeon_id", ""))
			return "KEYS %s X%d" % [dungeon_id, Game.get_small_keys(dungeon_id)]
		"map":
			var dungeon_id := str(row.get("dungeon_id", ""))
			return "MAP %s %s" % [dungeon_id, "ON" if Game.has_dungeon_map(dungeon_id) else "OFF"]
		"wayfinder":
			var dungeon_id := str(row.get("dungeon_id", ""))
			return "WAYFINDER %s %s" % [dungeon_id, "ON" if Game.has_wayfinder(dungeon_id) else "OFF"]
		"boss_key":
			var dungeon_id := str(row.get("dungeon_id", ""))
			return "BOSS KEY %s %s" % [dungeon_id, "ON" if Game.has_boss_key(dungeon_id) else "OFF"]
		"max_health":
			return "MAX HP %d" % Game.player_max_health
		"refill":
			return "REFILL HEALTH"
		"currency":
			return "CURRENCY %d" % Game.currency
		"flag":
			var entry: Dictionary = row.get("entry", {})
			return "%s %s" % [str(entry.get("label", entry.get("id", ""))), "ON" if DebugCatalog.flag_is_on(entry) else "OFF"]
		"invincible":
			return "INVINCIBLE %s" % ("ON" if invincible else "OFF")
		"noclip":
			return "NOCLIP %s" % ("ON" if noclip else "OFF")
		"one_hit":
			return "ONE HIT SWORD %s" % ("ON" if one_hit_kill else "OFF")
		"reveal":
			return "REVEAL CHECKS %s" % ("ON" if reveal_checks else "OFF")
		_:
			return str(row.get("label", ""))


func _first_selectable() -> int:
	for i in _rows.size():
		if bool(_rows[i].get("selectable", true)):
			return i
	return 0


func _clamp_selection() -> void:
	if _rows.is_empty():
		_index = 0
		_scroll = 0
		return
	_index = clampi(_index, 0, _rows.size() - 1)
	if not bool(_rows[_index].get("selectable", true)):
		_index = _first_selectable()
	if _index < _scroll:
		_scroll = _index
	if _index >= _scroll + VISIBLE_ROWS:
		_scroll = _index - VISIBLE_ROWS + 1
	_scroll = clampi(_scroll, 0, maxi(_rows.size() - VISIBLE_ROWS, 0))


func _apply_cheats() -> void:
	_sync_debug_mode()
	var player := _player()
	if player == null:
		_saved_mask = -1
		return
	if DebugFlags.enabled() and noclip:
		if _saved_mask < 0:
			_saved_mask = player.collision_mask
		player.collision_mask = _saved_mask & ~DebugCatalog.WORLD_LAYER
	elif _saved_mask >= 0:
		player.collision_mask = _saved_mask
		_saved_mask = -1


func _set_debug_mode_flag(field: String, value: bool) -> void:
	var debug_mode := get_node_or_null("/root/DebugMode")
	if debug_mode != null:
		debug_mode.set(field, value)


func _sync_debug_mode() -> void:
	var debug_mode := get_node_or_null("/root/DebugMode")
	if debug_mode == null:
		return
	if not DebugFlags.enabled():
		debug_mode.infinite_health = false
		debug_mode.infinite_damage = false
		return
	if invincible:
		debug_mode.infinite_health = true
	if one_hit_kill:
		debug_mode.infinite_damage = true


func _reset_cheats() -> void:
	invincible = false
	noclip = false
	one_hit_kill = false
	reveal_checks = false
	var debug_mode := get_node_or_null("/root/DebugMode")
	if debug_mode != null:
		debug_mode.infinite_health = false
		debug_mode.infinite_damage = false


func _reload_current_room() -> void:
	_set_open(false)
	var scene := get_tree().current_scene
	if scene == null:
		return
	var path := scene.scene_file_path
	if path == "":
		return
	Game.arrival_marker = ""
	Game.arrival_facing = Vector2.ZERO
	get_tree().paused = false
	get_tree().change_scene_to_file(path)


func _player() -> Player:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	return scene.get_node_or_null("Player") as Player


func _draw_all() -> void:
	if DebugFlags.enabled() and reveal_checks:
		_draw_check_overlay()
	if not _open or not DebugFlags.enabled():
		return
	_canvas.draw_rect(Rect2(Vector2.ZERO, _canvas.size), Color(0, 0, 0, 0.45))
	_canvas.draw_rect(PANEL, PANEL_COLOR)
	_canvas.draw_rect(PANEL, BORDER_COLOR, false, 6.0)
	_draw_tabs()
	_draw_rows()
	var hint := "Q/E TAB  ARROWS  A OK"
	PixelFont.draw_text(_canvas, Vector2(PANEL.position.x + 24, PANEL.end.y - 48), hint, DIM_TEXT)


func _draw_tabs() -> void:
	var x := PANEL.position.x + 24.0
	var y := PANEL.position.y + 18.0
	for i in TABS.size():
		var color := SELECT_COLOR if i == _tab else DIM_TEXT
		PixelFont.draw_text(_canvas, Vector2(x, y), TABS[i], color)
		x += PixelFont.text_width(TABS[i]) + 48


func _draw_rows() -> void:
	var y := PANEL.position.y + 84.0
	var last := mini(_scroll + VISIBLE_ROWS, _rows.size())
	for i in range(_scroll, last):
		var row: Dictionary = _rows[i]
		var selected := i == _index
		var header := not bool(row.get("selectable", true))
		var color := SELECT_COLOR if selected else (BORDER_COLOR if header else TEXT_COLOR)
		var prefix := ">" if selected else " "
		var text := prefix + _row_label(row)
		PixelFont.draw_text(_canvas, Vector2(PANEL.position.x + 24, y), text, color)
		y += ROW_H


func _draw_check_overlay() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	for chest in DebugCatalog.chests_in(scene):
		var check_id := chest.get_chest_id()
		var placed := Game.placed_item(check_id)
		var item_label := placed.item_name if placed != null else "?"
		var text := "%s %s" % [check_id, item_label]
		var pos := chest.get_global_transform_with_canvas().origin + Vector2(-120, -96)
		PixelFont.draw_text(_canvas, pos, text, OVERLAY_COLOR)
