class_name C2Hook
extends StaticBody2D
## Placeholder for an optional come-back-later obstacle (constraint C2) that a
## later dungeon's item clears. It blocks until cleared. It clears when hit by
## required_item (melee, shot, or fire source), or on interact while the hero
## owns required_item. The cleared state is saved as a room flag.
## With required_item empty (item not built yet) it simply stays in place.

const CLEAR_SFX := preload("res://assets/audio/sfx/sfx_interact.ogg")

signal cleared

## The later item that clears this hook. Matched by table entry, never by name.
@export var required_item: ItemData
## Saved flag id, such as "d1_c2_burrow". Empty uses "room scene path#node name".
@export var flag_id: String = ""
## Short design note shown to level builders; never shown in game.
@export_multiline var design_note: String = ""

var is_cleared: bool = false


func _ready() -> void:
	add_to_group("c2_hooks")
	add_to_group("fan_targets")
	if Game.has_flag(get_flag_id()):
		_clear(false)


func get_flag_id() -> String:
	return flag_id if flag_id != "" else Game.node_key(self)


func take_damage(_amount: int, _from_dir: Vector2 = Vector2.ZERO, source: ItemData = null) -> void:
	if required_item != null and Game.same_item(source, required_item):
		clear()


func interact(_player: Player) -> void:
	if required_item != null and Game.has_item(required_item):
		clear()


func receive_gust(_dir: Vector2, item: ItemData) -> void:
	if required_item != null and Game.same_item(item, required_item):
		clear()


func clear() -> void:
	if is_cleared:
		return
	Game.set_flag(get_flag_id())
	Game.play_sfx(CLEAR_SFX)
	_clear(true)


func _clear(animate: bool) -> void:
	is_cleared = true
	for child in get_children():
		var shape := child as CollisionShape2D
		if shape != null:
			shape.set_deferred("disabled", true)
	var hurt := get_node_or_null("Hurtbox/CollisionShape2D") as CollisionShape2D
	if hurt != null:
		hurt.set_deferred("disabled", true)
	cleared.emit()
	var art := get_node_or_null("Art") as CanvasItem
	if art == null:
		return
	if not animate:
		art.visible = false
		return
	var t := create_tween()
	t.tween_property(art, "modulate:a", 0.0, 0.3)
	t.tween_callback(art.hide)
