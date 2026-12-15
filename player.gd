class_name Player
extends CharacterBody2D
## Top-down, 8-direction player controller with a basic sword and one item slot.
##
## States: IDLE, WALK and ATTACK. Movement is read from the Input Map actions
## move_up / move_down / move_left / move_right (see project.godot).
## "attack" swings the sword, "use_item" uses whatever is in the item slot
## (empty for now), and "interact" is still a stub that only emits a signal.

## Emitted when the "interact" action is pressed. Hook up doors, signs, etc. later.
signal interacted(facing: Vector2)
## Emitted when a sword swing starts.
signal attacked(facing: Vector2)
## Emitted when the sword hits something that can take damage.
signal sword_hit(target: Node, damage: int)
## Emitted when use_item() is called with an item in the slot.
signal item_used(item: Resource)
## Emitted whenever the state machine changes state.
signal state_changed(old_state: State, new_state: State)

enum State { IDLE, WALK, ATTACK }

## Walking speed in pixels per second.
@export var walk_speed: float = 90.0
## Damage the sword deals per hit.
@export var sword_damage: int = 1
## How long one sword swing lasts, in seconds. The player stands still meanwhile.
@export var swing_duration: float = 0.2

## The single equipped-item slot. Empty (null) for now.
## Items are data: this will hold an entry from the item data table (a Resource),
## never a hardcoded item type. See AGENTS.md, Core Architecture Rule.
var item_slot: Resource = null

## Current state of the state machine.
var state: State = State.IDLE
## Last non-zero input direction (normalized, 8-direction). Starts facing down.
var facing: Vector2 = Vector2.DOWN
## Facing snapped to 4 directions, used to pick sprite animations.
var facing_4: Vector2 = Vector2.DOWN

var _attack_time_left: float = 0.0
## Instance ids already hit during the current swing, so each target is hit once per swing.
var _swing_hits: Dictionary = {}

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _sword: Node2D = $Sword
@onready var _slash: Sprite2D = $Sword/Slash
@onready var _hitbox: Area2D = $Sword/Hitbox
@onready var _hitbox_shape: CollisionShape2D = $Sword/Hitbox/CollisionShape2D


func _ready() -> void:
	_sword.visible = false
	_hitbox_shape.disabled = true
	_enter_state(state)


func _physics_process(delta: float) -> void:
	if state == State.ATTACK:
		_process_attack(delta)
		move_and_slide()
		return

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
			_play_animation("idle")
		State.WALK:
			velocity = input_dir * walk_speed  # get_vector already limits length to 1.0
			_play_animation("walk")  # refresh in case facing changed mid-walk

	move_and_slide()

	if Input.is_action_just_pressed("interact"):
		_on_interact()
	if Input.is_action_just_pressed("attack"):
		attack()
	elif Input.is_action_just_pressed("use_item"):
		use_item()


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
		State.ATTACK:
			_start_swing()


func _exit_state(s: State) -> void:
	if s == State.ATTACK:
		_end_swing()


# --- Sword -----------------------------------------------------------------

## Starts a sword swing in the facing direction. Ignored while already swinging.
func attack() -> void:
	if state == State.ATTACK:
		return
	_change_state(State.ATTACK)
	attacked.emit(facing_4)


func _start_swing() -> void:
	velocity = Vector2.ZERO
	_attack_time_left = swing_duration
	_swing_hits.clear()
	_sword.rotation = facing_4.angle()
	# Draw the sword behind the hero when facing up, in front otherwise.
	_sword.z_index = -1 if facing_4 == Vector2.UP else 1
	_slash.frame = 0
	_sword.visible = true
	_hitbox_shape.set_deferred("disabled", false)
	_play_animation("attack")


func _end_swing() -> void:
	_sword.visible = false
	_hitbox_shape.set_deferred("disabled", true)
	_swing_hits.clear()


func _process_attack(delta: float) -> void:
	velocity = Vector2.ZERO
	_attack_time_left -= delta
	var progress: float = clampf(1.0 - _attack_time_left / swing_duration, 0.0, 1.0)
	_slash.frame = mini(int(progress * _slash.hframes), _slash.hframes - 1)
	_apply_sword_hits()
	if _attack_time_left <= 0.0:
		var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		_change_state(State.WALK if input_dir != Vector2.ZERO else State.IDLE)


## Damages every hurtbox overlapping the sword hitbox, at most once per swing.
func _apply_sword_hits() -> void:
	for area: Area2D in _hitbox.get_overlapping_areas():
		var target: Node = area.owner if area.owner != null else area.get_parent()
		if target == null or target == self or not target.has_method("take_damage"):
			continue
		var id: int = target.get_instance_id()
		if _swing_hits.has(id):
			continue
		_swing_hits[id] = true
		target.take_damage(sword_damage, facing_4)
		sword_hit.emit(target, sword_damage)


# --- Item slot ---------------------------------------------------------------

## Uses the item in the slot. Does nothing yet: the slot is empty.
## TODO: once the item data table exists, item_slot will hold an entry from it,
## and this will run that entry's use behaviour (e.g. a "use_scene" or effect
## defined in the data). Never branch on specific item names here.
func use_item() -> void:
	if item_slot == null:
		return
	item_used.emit(item_slot)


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


# --- Animation -------------------------------------------------------------

## Plays "<base>_<direction>" (e.g. idle_down, walk_left, attack_up) if it exists.
## The frames live in art/player_frames.tres (built by tools/gen_sprites.py).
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
