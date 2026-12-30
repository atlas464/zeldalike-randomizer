class_name WindWheel
extends Node2D
## Wind wheel spun by a Galeleaf Fan gust. A spun wheel stays spun.
## Wheels that open a shutter or start a lift can be used from either side.

const SPIN_SFX := preload("res://assets/audio/sfx/sfx_interact.ogg")
const PROPS := preload("res://art/dungeon3/sunbleached_sky_shrine_props.png")

## Saved flag. Empty uses "room scene path#node name".
@export var flag_id: String = ""
## Optional shutter or door this wheel opens. Empty leaves the wheel as a switch only.
@export var opens_door_path: NodePath
## "gale" or "vane" to also set the matching Game switch field. Empty for a local wheel.
@export var game_switch: String = ""

var is_spun: bool = false

@onready var _art: Sprite2D = $Art


func _ready() -> void:
	add_to_group("fan_targets")
	add_to_group("wind_wheels")
	if Game.has_flag(get_flag_id()):
		_apply_spun(false)
	else:
		_paint()


func get_flag_id() -> String:
	return flag_id if flag_id != "" else Game.node_key(self)


func receive_gust(_dir: Vector2, item: ItemData) -> void:
	if is_spun:
		return
	if item == null or not item.galeleaf_fan:
		return
	spin()


func spin() -> void:
	if is_spun:
		return
	Game.set_flag(get_flag_id())
	if game_switch == "gale":
		Game.gale_switch_spun = true
	elif game_switch == "vane":
		Game.vane_wheel_spun = true
	Game.play_sfx(SPIN_SFX)
	_apply_spun(true)
	get_tree().call_group("wind_bridges", "refresh")
	get_tree().call_group("wind_seals", "refresh")
	get_tree().call_group("wind_lifts", "refresh")


func _apply_spun(animate: bool) -> void:
	is_spun = true
	_paint()
	var door := get_node_or_null(opens_door_path)
	if door != null and door.has_method("set_sealed"):
		door.set_sealed(false)
	if animate and _art != null:
		var tween := create_tween()
		tween.tween_property(_art, "rotation", TAU, 0.35)


func _paint() -> void:
	if _art == null:
		return
	_art.texture = PROPS
	_art.region_enabled = true
	_art.region_rect = Rect2(32, 0, 32, 32) if is_spun else Rect2(0, 0, 32, 32)
