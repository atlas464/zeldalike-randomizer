extends CanvasLayer
## Top-bar HUD in the classic 16-bit layout (docs/DUNGEON_1.md, rules U1-U6).
## Top-left: equipped item frame, small-key count, currency, Boss Key badge.
## Top-right: heart row (full, half, empty). Nothing covers the playfield
## centre. Redraws only when Game signals a change.

const BAR_HEIGHT := 16
const HEARTS := preload("res://art/ui_hearts.png")
const KEY_ICON := preload("res://art/ui_key.png")
const CURRENCY_ICON := preload("res://art/ui_currency.png")
const BOSS_KEY_ICON := preload("res://art/ui_boss_key.png")
const HEARTS_PER_ROW := 10
const BAR_COLOR := Color(0.06, 0.05, 0.09, 0.82)
const FRAME_COLOR := Color(0.85, 0.72, 0.38)
const TEXT_COLOR := Color(0.96, 0.94, 0.88)

@onready var _bar: Control = $Bar


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bar.draw.connect(_draw_bar)
	Game.equipment_changed.connect(_on_changed.unbind(1))
	Game.keys_changed.connect(_on_changed.unbind(1))
	Game.currency_changed.connect(_on_changed.unbind(1))
	Game.health_changed.connect(_on_changed.unbind(2))
	Game.dungeon_items_changed.connect(_on_changed)
	_refresh()


func _process(_delta: float) -> void:
	# Hidden on the title screen; shown everywhere the hero plays.
	var scene := get_tree().current_scene
	var show := scene == null or not scene.scene_file_path.ends_with("title_screen.tscn")
	if visible != show:
		visible = show


func _on_changed() -> void:
	_refresh()


func _refresh(_item: ItemData = null) -> void:
	_bar.queue_redraw()


func _draw_bar() -> void:
	var width := _bar.size.x
	_bar.draw_rect(Rect2(0, 0, width, BAR_HEIGHT), BAR_COLOR)
	_bar.draw_line(Vector2(0, BAR_HEIGHT - 0.5), Vector2(width, BAR_HEIGHT - 0.5), Color(0, 0, 0, 0.9))
	# Equipped item frame.
	_bar.draw_rect(Rect2(2, 1, 14, 14), FRAME_COLOR, false, 1.0)
	var item := Game.equipped_item()
	if item != null and item.icon != null:
		_bar.draw_texture_rect(item.icon, Rect2(3, 2, 12, 12), false)
	# Small keys.
	var x := 22.0
	_bar.draw_texture(KEY_ICON, Vector2(x, 4))
	PixelFont.draw_text(_bar, Vector2(x + 9, 6), "%d" % Game.get_small_keys(), TEXT_COLOR)
	# Currency.
	x = 44.0
	_bar.draw_texture(CURRENCY_ICON, Vector2(x, 4))
	PixelFont.draw_text(_bar, Vector2(x + 9, 6), "%03d" % Game.currency, TEXT_COLOR)
	# Boss Key badge.
	if Game.has_boss_key():
		_bar.draw_texture(BOSS_KEY_ICON, Vector2(72, 4))
	_draw_hearts(width)


func _draw_hearts(width: float) -> void:
	var hearts := ceili(Game.player_max_health / 2.0)
	var per_row := mini(hearts, HEARTS_PER_ROW)
	var left := width - 3.0 - per_row * 9.0
	for i in hearts:
		var units := clampi(Game.player_health - i * 2, 0, 2)
		var frame := 0 if units == 2 else (1 if units == 1 else 2)
		var row := floori(i / float(HEARTS_PER_ROW))
		var col := i % HEARTS_PER_ROW
		var pos := Vector2(left + col * 9.0, (4 if hearts <= HEARTS_PER_ROW else 0) + row * 8)
		_bar.draw_texture_rect_region(HEARTS, Rect2(pos, Vector2(8, 8)), Rect2(frame * 8, 0, 8, 8))
