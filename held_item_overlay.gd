extends CanvasLayer
## Pickup text box and a held-item readout. Lives as an autoload so the
## indicator stays visible across rooms. Chest.gd asks it to name a pickup.
## Does not replace the HUD or pause menu.

const BOX := Rect2(96, 744, 1728, 288)
const BOX_COLOR := Color(0.06, 0.05, 0.09, 0.94)
const BORDER_COLOR := Color(0.85, 0.72, 0.38)
const TEXT_COLOR := Color(0.96, 0.94, 0.88)
const HINT_COLOR := Color(0.7, 0.68, 0.62)
const INDICATOR_Y := 1008.0

var _message: String = ""
var _showing: bool = false
var _paused_for_box: bool = false

@onready var _canvas: Control = $Canvas


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	_canvas.draw.connect(_draw_overlay)
	Game.equipment_changed.connect(_on_changed.unbind(1))
	Game.keys_changed.connect(_on_changed.unbind(1))
	Game.dungeon_items_changed.connect(_on_changed)
	Game.item_collected.connect(_on_changed.unbind(1))
	_refresh_visibility()


func _process(_delta: float) -> void:
	_refresh_visibility()
	if _showing:
		_canvas.queue_redraw()


## Shows a text box naming the item just received from a chest.
func show_received(item: ItemData) -> void:
	if item == null:
		return
	var received := item.item_name.strip_edges()
	if received == "":
		received = "ITEM"
	show_notice("YOU GOT %s" % received.to_upper())


## Shows a short text box, such as a closed overworld door notice.
func show_notice(text: String) -> void:
	if text.strip_edges() == "":
		return
	_message = text
	_showing = true
	_canvas.visible = true
	if not get_tree().paused:
		get_tree().paused = true
		_paused_for_box = true
	_canvas.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not _showing or event.is_echo():
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("attack"):
		_dismiss()
		get_viewport().set_input_as_handled()


func _dismiss() -> void:
	_showing = false
	_message = ""
	if _paused_for_box:
		_paused_for_box = false
		if not PauseMenu.is_open():
			get_tree().paused = false
	_canvas.queue_redraw()


func _on_changed() -> void:
	_canvas.queue_redraw()


func _refresh_visibility() -> void:
	var scene := get_tree().current_scene
	var path := scene.scene_file_path if scene != null else ""
	var show := path != "" and not path.ends_with("title_screen.tscn")
	if visible != show:
		visible = show
	if show:
		_canvas.queue_redraw()


func _draw_overlay() -> void:
	_draw_indicator()
	if _showing:
		_draw_box()


func _draw_indicator() -> void:
	var parts: PackedStringArray = PackedStringArray()
	var keys := Game.get_small_keys()
	if keys > 0:
		parts.append("KEY %d" % keys)
	if Game.has_boss_key():
		parts.append("BOSS KEY")
	if Game.has_dungeon_map():
		parts.append("MAP")
	if Game.has_wayfinder():
		parts.append("WAYFINDER")
	var equipped := Game.equipped_item()
	if equipped != null and equipped.item_name != "":
		parts.append(equipped.item_name.to_upper())
	if parts.is_empty():
		return
	var text := "  ".join(parts)
	PixelFont.draw_text(_canvas, Vector2(48, INDICATOR_Y), text, TEXT_COLOR)


func _draw_box() -> void:
	_canvas.draw_rect(BOX, BOX_COLOR)
	_canvas.draw_rect(BOX, BORDER_COLOR, false, 6.0)
	PixelFont.draw_text(_canvas, Vector2(BOX.position.x + 48, BOX.position.y + 72), _message, TEXT_COLOR)
	PixelFont.draw_text(_canvas, Vector2(BOX.position.x + 48, BOX.position.y + 168), "PRESS SPACE", HINT_COLOR)
