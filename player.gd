class_name Player
extends CharacterBody2D
## Top-down, 8-direction player controller (controls scaffold only).
##
## States: IDLE and WALK. Movement is read from the Input Map actions
## move_up / move_down / move_left / move_right (see project.godot).
## interact and attack are stubs that only emit signals and print.

## Emitted when the "interact" action is pressed. Hook up doors, signs, etc. later.
signal interacted(facing: Vector2)
## Emitted when the "attack" action is pressed. Hook up a sword/hitbox later.
signal attacked(facing: Vector2)
## Emitted whenever the state machine changes state.
signal state_changed(old_state: State, new_state: State)

enum State { IDLE, WALK }

## Walking speed in pixels per second.
@export var walk_speed: float = 90.0

## Current state of the state machine.
var state: State = State.IDLE
## Last non-zero input direction (normalized, 8-direction). Starts facing down.
var facing: Vector2 = Vector2.DOWN
## Facing snapped to 4 directions, used to pick sprite animations.
var facing_4: Vector2 = Vector2.DOWN

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	_enter_state(state)


func _physics_process(_delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	if input_dir != Vector2.ZERO:
		facing = input_dir.normalized()
		facing_4 = _snap_to_4_dir(facing)

	# State transitions.
	var wanted: State = State.WALK if input_dir != Vector2.ZERO else State.IDLE
	if wanted != state:
		_change_state(wanted)

	# Per-state update.
	match state:
		State.IDLE:
			velocity = Vector2.ZERO
		State.WALK:
			velocity = input_dir * walk_speed  # get_vector already limits length to 1.0

	move_and_slide()

	if Input.is_action_just_pressed("interact"):
		_on_interact()
	if Input.is_action_just_pressed("attack"):
		_on_attack()


func _change_state(new_state: State) -> void:
	var old_state: State = state
	_exit_state(old_state)
	state = new_state
	_enter_state(new_state)
	state_changed.emit(old_state, new_state)


func _enter_state(s: State) -> void:
	match s:
		State.IDLE:
			_play_animation("idle")
		State.WALK:
			_play_animation("walk")


func _exit_state(_s: State) -> void:
	# Nothing to clean up yet. TODO: stop timers/effects when states are added.
	pass


# --- Facing helpers --------------------------------------------------------

## Snaps a direction to the nearest cardinal direction (ties favor horizontal).
func _snap_to_4_dir(dir: Vector2) -> Vector2:
	if absf(dir.x) >= absf(dir.y):
		return Vector2.RIGHT if dir.x > 0.0 else Vector2.LEFT
	return Vector2.DOWN if dir.y > 0.0 else Vector2.UP


func _facing_name() -> String:
	match facing_4:
		Vector2.UP:
			return "up"
		Vector2.LEFT:
			return "left"
		Vector2.RIGHT:
			return "right"
		_:
			return "down"


# --- Animation placeholders ------------------------------------------------

## Plays "<base>_<direction>" (e.g. idle_down, walk_left) if it exists.
## TODO: add real SpriteFrames animations named idle_up/down/left/right and
## walk_up/down/left/right to the AnimatedSprite2D; this will then just work.
func _play_animation(base: String) -> void:
	if _sprite == null or _sprite.sprite_frames == null:
		return
	var anim_name: StringName = StringName("%s_%s" % [base, _facing_name()])
	if _sprite.sprite_frames.has_animation(anim_name):
		if _sprite.animation != anim_name or not _sprite.is_playing():
			_sprite.play(anim_name)


# --- Action stubs ----------------------------------------------------------

func _on_interact() -> void:
	# TODO: check for an interactable in front of the player (RayCast2D/Area2D).
	print("interact (stub) facing ", facing_4)
	interacted.emit(facing_4)


func _on_attack() -> void:
	# TODO: add an attack state, sword hitbox and attack animation.
	print("attack (stub) facing ", facing_4)
	attacked.emit(facing_4)
