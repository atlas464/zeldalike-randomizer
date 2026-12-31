class_name Brazier
extends StaticBody2D
## A brazier that lights when ignite() is called by a fire shot.
## persistent braziers save their lit state as a room flag. Timed braziers
## (timer_seconds > 0) go out after that many seconds and are never saved.
## Puzzles listen to lit_changed or read is_lit; the brazier knows no puzzle.

const LIGHT_SFX := preload("res://assets/audio/sfx/sfx_fire_burst.wav")
const FLICKER_RATE := 6.0

signal lit_changed(is_lit: bool)

## Save the lit state for the rest of the run. Ignored for timed braziers.
@export var persistent: bool = true
## Seconds the flame lasts. 0 keeps it lit until extinguish() is called.
@export var timer_seconds: float = 0.0
@export var start_lit: bool = false
## When true, interact lights this brazier. Used for local circuit puzzles
## that must be solvable before the dungeon's fire item is found.
@export var interact_ignites: bool = false
## Saved flag id. Empty uses "room scene path#node name".
@export var flag_id: String = ""

var is_lit: bool = false
var time_left: float = 0.0
var _flicker: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group("braziers")
	if start_lit or (_saves_state() and Game.has_flag(get_flag_id())):
		_set_lit(true, false)
	else:
		_paint()


func _process(delta: float) -> void:
	if not is_lit:
		return
	_flicker += delta * FLICKER_RATE
	_sprite.frame = 1 + (int(_flicker) % 2)
	if timer_seconds > 0.0:
		time_left -= delta
		# Blink in the last second as a warning.
		_sprite.modulate.a = 0.5 if time_left < 1.0 and int(time_left * 10.0) % 2 == 0 else 1.0
		if time_left <= 0.0:
			extinguish()


func get_flag_id() -> String:
	return flag_id if flag_id != "" else Game.node_key(self)


func _saves_state() -> bool:
	return persistent and timer_seconds <= 0.0


func interact(_player: Player) -> void:
	if interact_ignites:
		ignite()


## Lights the brazier. Relighting a timed brazier restarts its timer.
func ignite() -> void:
	if is_lit:
		time_left = timer_seconds
		return
	Game.play_sfx(LIGHT_SFX)
	_set_lit(true, true)


## Puts the flame out. Clears the saved flag on persistent braziers.
func extinguish() -> void:
	if not is_lit:
		return
	if _saves_state():
		Game.set_flag(get_flag_id(), false)
	_set_lit(false, true)


func _set_lit(on: bool, save: bool) -> void:
	is_lit = on
	time_left = timer_seconds if on else 0.0
	if on and save and _saves_state():
		Game.set_flag(get_flag_id())
	_paint()
	lit_changed.emit(on)


func _paint() -> void:
	_sprite.modulate.a = 1.0
	_sprite.frame = 1 if is_lit else 0
