class_name SwingAnchor
extends Node2D
## A swing branch or vine post. The Vine Whip hops the hero to the far landing.
## The far side can always swing back (I8). A timed anchor is only usable
## while its window is open.

const SWING_SFX := preload("res://assets/audio/sfx/sfx_swing_light.ogg")

## Landing on this side of the gap.
@export var near_landing: Vector2 = Vector2(-120, 0)
## Landing on the far side of the gap.
@export var far_landing: Vector2 = Vector2(120, 0)
## When true, the branch retracts on a timer.
@export var timed: bool = false
@export var open_time: float = 1.6
@export var closed_time: float = 1.2

var _open: bool = true
var _clock: float = 0.0

@onready var _art: Sprite2D = $Art


func _ready() -> void:
	add_to_group("swing_anchors")
	_paint()


func _process(delta: float) -> void:
	if not timed:
		return
	_clock += delta
	var span := open_time if _open else closed_time
	if _clock >= span:
		_clock = 0.0
		_open = not _open
		_paint()


func is_open() -> bool:
	return _open


func try_swing(player: Player) -> bool:
	if player == null or player.is_hopping():
		return false
	if timed and not _open:
		return false
	var whip := player.item_slot as ItemData
	if whip == null or not whip.vine_whip:
		return false
	var near := global_position + near_landing
	var far := global_position + far_landing
	var to_near := player.global_position.distance_to(near)
	var to_far := player.global_position.distance_to(far)
	var dest := far if to_near <= to_far else near
	Game.play_sfx(SWING_SFX)
	player.hop_to(dest, 0.35, 12.0)
	return true


func _paint() -> void:
	if _art == null:
		return
	_art.modulate = Color.WHITE if _open else Color(0.45, 0.45, 0.45)
