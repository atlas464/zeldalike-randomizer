extends CanvasLayer
## Inventory pause. Escape or Start toggles it. Choosing a row equips that item.

var _open: bool = false
var _index: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed("pause"):
		_set_open(not _open)
		get_viewport().set_input_as_handled()
		return
	if not _open:
		return
	if event.is_action_pressed("move_up") or event.is_action_pressed("item_prev"):
		_move(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_down") or event.is_action_pressed("item_next"):
		_move(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_equip_selected()
		get_viewport().set_input_as_handled()


func _set_open(open: bool) -> void:
	_open = open
	visible = open
	get_tree().paused = open
	if open:
		_rebuild()


func _rebuild() -> void:
	var list := $Root/List
	for child in list.get_children():
		list.remove_child(child)
		child.free()
	var count := Game.collected_paths.size()
	if count == 0:
		var empty := Label.new()
		empty.text = "No items"
		list.add_child(empty)
		_index = 0
		return
	var equipped := Game.collected_paths.find(Game.equipped_path)
	_index = equipped if equipped >= 0 else 0
	for path in Game.collected_paths:
		var item := load(path) as ItemData
		var row := Label.new()
		row.text = item.item_name if item != null else path
		list.add_child(row)
	_paint()


func _move(step: int) -> void:
	var count := Game.collected_paths.size()
	if count == 0:
		return
	_index = posmod(_index + step, count)
	_paint()


func _paint() -> void:
	var rows := $Root/List.get_children()
	for i in rows.size():
		var row := rows[i] as CanvasItem
		if row == null:
			continue
		row.modulate = Color(1.0, 0.86, 0.35) if i == _index else Color.WHITE


func _equip_selected() -> void:
	if Game.collected_paths.is_empty():
		return
	var item := load(Game.collected_paths[_index]) as ItemData
	if item == null:
		return
	Game.equip(item)
	_paint()
