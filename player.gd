class_name Player
extends CharacterBody2D
## Top-down, 8-direction player controller with a basic sword and one item slot.
##
## States: IDLE, WALK and ATTACK. Movement is read from the Input Map actions
## move_up / move_down / move_left / move_right (see project.godot).
## "attack" swings the sword, "use_item" uses whatever is in the item slot,
## and "interact" uses whatever is close to the player (a chest, for now).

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
## Emitted after the hero takes damage. amount is in half-heart units.
signal damaged(amount: int)
## Emitted when a ledge hop finishes.
signal hop_finished

enum State { IDLE, WALK, ATTACK }

## Walking speed in pixels per second.
@export var walk_speed: float = 540.0
## Damage the sword deals per hit.
@export var sword_damage: int = 1
## How long one sword swing lasts, in seconds. The player stands still meanwhile.
@export var swing_duration: float = 0.2
## Test-drive the v2 hero sheet. Turn off to restore the old sprite, collision, and hitbox.
@export var use_hero_v2: bool = true
## Seconds of invulnerability (with blinking) after taking a hit.
@export var invulnerable_time: float = 0.8
## Initial knockback speed when hit, in pixels per second.
@export var hurt_knockback_speed: float = 900.0
## How long knockback overrides movement, in seconds.
@export var hurt_knockback_time: float = 0.15

## The single equipped-item slot. Empty until a chest (or similar) fills it.
## Items are data: this holds an entry from the item data table (a Resource),
## never a hardcoded item type. See AGENTS.md, Core Architecture Rule.
var item_slot: Resource = null

## Current state of the state machine.
var state: State = State.IDLE
## Last non-zero input direction (normalized, 8-direction). Starts facing down.
var facing: Vector2 = Vector2.DOWN
## Facing snapped to 4 directions, used to pick sprite animations.
var facing_4: Vector2 = Vector2.DOWN

var _attack_time_left: float = 0.0
## Latched from _unhandled_input so a short E or Space tap is not missed between physics ticks.
var _interact_pressed: bool = false
## How close the hero must be to open a chest, from any side.
const INTERACT_REACH: float = 168.0
const SWING_LIGHT := preload("res://assets/audio/sfx/sfx_swing_light.ogg")
const SWING_HEAVY := preload("res://assets/audio/sfx/sfx_swing_heavy.ogg")
const USE_ITEM_SFX := preload("res://assets/audio/sfx/sfx_use_item.ogg")
const ARROW_SCENE := preload("res://arrow.tscn")
const FIRE_SHOT_SCENE := preload("res://emberseed_projectile.tscn")
const HURT_SFX := preload("res://assets/audio/sfx/sfx_player_hurt.wav")
const LEGACY_FRAMES := preload("res://art/player_frames.tres")
const STEP_GRASS: Array[AudioStream] = [
	preload("res://assets/audio/sfx/sfx_footstep_grass_01.ogg"),
	preload("res://assets/audio/sfx/sfx_footstep_grass_02.ogg"),
]
const STEP_STONE: Array[AudioStream] = [
	preload("res://assets/audio/sfx/sfx_footstep_stone_01.ogg"),
	preload("res://assets/audio/sfx/sfx_footstep_stone_02.ogg"),
]
var _step_wait: float = 0.0
var _step_index: int = 0
var _step_sfx: AudioStreamPlayer
## Instance ids already hit during the current swing, so each target is hit once per swing.
var _swing_hits: Dictionary = {}
## The swing in progress. Sword and melee items share this; only the bound data changes.
var _swing_damage: int = 1
var _swing_duration_now: float = 0.2
var _swing_animation: String = "attack"
var _swing_is_sword: bool = true
var _swing_root: Node2D
var _swing_sprite: Sprite2D
var _swing_hitbox: Area2D
var _swing_shape: CollisionShape2D
## Raw movement input from the last physics tick. Read by ledges.
var move_input: Vector2 = Vector2.ZERO
var _invulnerable_left: float = 0.0
var _knockback_left: float = 0.0
var _knockback_velocity: Vector2 = Vector2.ZERO
var _item_cooldown_left: float = 0.0
## True while hopping a ledge or after defeat; input and physics are ignored.
var _locked: bool = false
var _defeated: bool = false
## Unscaled sword hitbox, used by debug hitbox scale.
var _base_sword_size: Vector2 = Vector2(84, 120)
var _base_sword_offset: Vector2 = Vector2(66, 0)
var _hitbox_scale: float = 1.0

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _body_shape: CollisionShape2D = $CollisionShape2D
## Damage receiver, separate from the solid body (docs/HITBOXES.md HB1).
@onready var _hurtbox_shape: CollisionShape2D = $Hurtbox/CollisionShape2D
@onready var _sword: Node2D = $Sword
@onready var _slash: Sprite2D = $Sword/Slash
@onready var _hitbox: Area2D = $Sword/Hitbox
@onready var _hitbox_shape: CollisionShape2D = $Sword/Hitbox/CollisionShape2D
@onready var _hammer: Node2D = $Hammer
@onready var _hammer_sprite: Sprite2D = $Hammer/Swing
@onready var _hammer_hitbox: Area2D = $Hammer/Hitbox
@onready var _hammer_shape: CollisionShape2D = $Hammer/Hitbox/CollisionShape2D
@onready var _swing_sfx: AudioStreamPlayer = $SwingSfx
var _legacy_frames: SpriteFrames
var _legacy_sprite_offset: Vector2 = Vector2(0, -48)
var _legacy_body_size: Vector2 = Vector2(60, 36)
var _legacy_body_offset: Vector2 = Vector2(0, 30)
var _legacy_sword_size: Vector2 = Vector2(84, 120)
var _legacy_sword_offset: Vector2 = Vector2(66, 0)
var _legacy_swing_duration: float = 0.2


func _ready() -> void:
	_step_sfx = AudioStreamPlayer.new()
	_step_sfx.volume_db = -8.0
	add_child(_step_sfx)
	_sword.visible = false
	_hammer.visible = false
	_hitbox_shape.disabled = true
	_hammer_shape.disabled = true
	_capture_legacy_art()
	_apply_hero_art()
	_bind_sword()
	_store_sword_hitbox()
	_enter_state(state)


func _physics_process(delta: float) -> void:
	_update_hurt_timers(delta)
	_item_cooldown_left = maxf(_item_cooldown_left - delta, 0.0)
	if _locked or _defeated:
		velocity = Vector2.ZERO
		move_input = Vector2.ZERO
		return
	if _knockback_left > 0.0:
		_knockback_left -= delta
		velocity = _knockback_velocity
		_knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, hurt_knockback_speed * 6.0 * delta)
		move_and_slide()
		return
	if Input.is_action_just_pressed("item_prev"):
		Game.cycle_equipped(-1)
	elif Input.is_action_just_pressed("item_next"):
		Game.cycle_equipped(1)
	if state == State.ATTACK:
		_process_attack(delta)
		move_and_slide()
		return

	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	move_input = input_dir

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
			_step_wait = 0.0
			_play_animation("idle")
		State.WALK:
			velocity = input_dir * walk_speed  # get_vector already limits length to 1.0
			_play_animation("walk")  # refresh in case facing changed mid-walk
			_step_wait -= delta
			if _step_wait <= 0.0:
				_step_wait = 0.32
				_play_footstep()

	move_and_slide()

	if _interact_pressed:
		_interact_pressed = false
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
	_bind_sword()
	_change_state(State.ATTACK)
	attacked.emit(facing_4)


func _bind_sword() -> void:
	_swing_damage = sword_damage
	# The hero slash is 267 ms from the json; the old sprite keeps swing_duration (0.2 s).
	_swing_duration_now = HeroV2.slash_duration_seconds() if use_hero_v2 else swing_duration
	_swing_animation = "attack"
	_swing_is_sword = true
	_swing_root = _sword
	_swing_sprite = _slash
	_swing_hitbox = _hitbox
	_swing_shape = _hitbox_shape


## Points the shared swing at a melee item's own animation, timing, and damage.
func _bind_item_swing(item: ItemData) -> void:
	_hammer_sprite.texture = item.swing_texture
	_hammer_sprite.hframes = maxi(item.swing_hframes, 1)
	_swing_damage = item.melee_damage
	_swing_duration_now = item.swing_duration
	_swing_animation = item.swing_animation if item.swing_animation != "" else "attack"
	_swing_is_sword = false
	_swing_root = _hammer
	_swing_sprite = _hammer_sprite
	_swing_hitbox = _hammer_hitbox
	_swing_shape = _hammer_shape


func _start_swing() -> void:
	velocity = Vector2.ZERO
	_attack_time_left = _swing_duration_now
	_swing_hits.clear()
	if use_hero_v2 and _swing_is_sword:
		_swing_root.rotation = 0.0
		_apply_v2_sword_hitbox()
	elif not _swing_is_sword:
		# Keep the hammer hitbox in unrotated feet-anchor coords; orient only the sprite.
		_swing_root.rotation = 0.0
		_hammer_sprite.rotation = facing_4.angle()
		_hammer_sprite.position = facing_4 * 84.0
	else:
		_swing_root.rotation = facing_4.angle()
	# Draw the swing behind the hero when facing up, in front otherwise.
	_swing_root.z_index = -1 if facing_4 == Vector2.UP else 1
	_swing_sprite.frame = 0
	# The sword is drawn in the hero frames. Keep the old slash strip hidden.
	_swing_root.visible = not _swing_is_sword
	_slash.visible = false
	_play_animation(_swing_animation)
	_play_swing_sfx()
	if use_hero_v2 and _swing_is_sword:
		# Strike frames own the hitbox. Do not leave it on for the whole swing.
		_sync_v2_sword_hitbox()
	elif not _swing_is_sword:
		_sync_hammer_hitbox()
	else:
		_swing_shape.set_deferred("disabled", false)


func _play_swing_sfx() -> void:
	_swing_sfx.stream = SWING_LIGHT if _swing_is_sword else SWING_HEAVY
	# Slight pitch variation so repeated swings are not identical.
	_swing_sfx.pitch_scale = randf_range(0.96, 1.05)
	_swing_sfx.play()


func _play_footstep() -> void:
	var scene := get_tree().current_scene
	var on_grass := scene != null and scene.scene_file_path.ends_with("overworld.tscn")
	var bank: Array[AudioStream] = STEP_GRASS if on_grass else STEP_STONE
	_step_sfx.stream = bank[_step_index]
	_step_index = (_step_index + 1) % bank.size()
	_step_sfx.pitch_scale = randf_range(0.94, 1.06)
	_step_sfx.play()


func _end_swing() -> void:
	_sword.visible = false
	_hammer.visible = false
	_hitbox_shape.set_deferred("disabled", true)
	_hammer_shape.set_deferred("disabled", true)
	_swing_hits.clear()


func _process_attack(delta: float) -> void:
	velocity = Vector2.ZERO
	_attack_time_left -= delta
	var duration: float = maxf(_swing_duration_now, 0.001)
	var progress: float = clampf(1.0 - _attack_time_left / duration, 0.0, 1.0)
	_swing_sprite.frame = mini(int(progress * _swing_sprite.hframes), _swing_sprite.hframes - 1)
	if use_hero_v2 and _swing_is_sword:
		_sync_v2_sword_hitbox()
	elif not _swing_is_sword:
		_sync_hammer_hitbox()
	if _swing_shape == null or not _swing_shape.disabled:
		_apply_swing_hits()
	var slash_done := _attack_time_left <= 0.0
	if use_hero_v2 and _swing_is_sword and _sprite != null and _sprite.sprite_frames != null:
		# Keep ATTACK up for the whole slash, even if a frame hitch shortens the timer.
		var last_frame := _sprite.sprite_frames.get_frame_count(_sprite.animation) - 1
		slash_done = slash_done and (not _sprite.is_playing() or _sprite.frame >= last_frame)
	if slash_done:
		var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		_change_state(State.WALK if input_dir != Vector2.ZERO else State.IDLE)


## Damages every hurtbox overlapping the active swing, at most once per swing.
func _apply_swing_hits() -> void:
	for area: Area2D in _swing_hitbox.get_overlapping_areas():
		var target: Node = area.owner if area.owner != null else area.get_parent()
		if target == null or target == self or not target.has_method("take_damage"):
			continue
		var id: int = target.get_instance_id()
		if _swing_hits.has(id):
			continue
		_swing_hits[id] = true
		var source: ItemData = null if _swing_is_sword else item_slot as ItemData
		var damage := _swing_damage
		if DebugMode.infinite_damage:
			damage = DebugMode.INFINITE_DAMAGE
		target.take_damage(damage, facing_4, source)
		if _swing_is_sword:
			sword_hit.emit(target, damage)


# --- Item slot ---------------------------------------------------------------

## Uses the item in the slot. Melee items run the sword's swing pattern with
## the animation, damage, and timing stored on the item. Never branch on names.
func use_item() -> void:
	if state == State.ATTACK or item_slot == null or _item_cooldown_left > 0.0:
		return
	var item := item_slot as ItemData
	if item != null:
		_item_cooldown_left = item.use_cooldown
	if item != null and item.melee_swing:
		_bind_item_swing(item)
		_change_state(State.ATTACK)
	elif item != null and item.fire_projectile:
		_fire_shot(item)
	elif item != null and item.ranged:
		_fire_ranged(item)
	elif item != null and item.vine_whip:
		VineWhip.use(self, item)
	elif item != null and item.galeleaf_fan:
		GaleleafFan.use(self, item)
	else:
		Game.play_sfx(USE_ITEM_SFX)
	item_used.emit(item_slot)


func _fire_ranged(item: ItemData) -> void:
	var host := get_tree().current_scene
	if host == null:
		return
	var arrow := ARROW_SCENE.instantiate() as Arrow
	host.add_child(arrow)
	arrow.global_position = global_position + facing_4 * (108.0 if use_hero_v2 else 72.0)
	arrow.launch(facing_4, item)
	Game.play_sfx(item.use_sound if item.use_sound != null else USE_ITEM_SFX)


## Fires a straight fire shot (data from the item row) in the facing direction.
func _fire_shot(item: ItemData) -> void:
	var host := get_tree().current_scene
	if host == null:
		return
	var shot := FIRE_SHOT_SCENE.instantiate() as EmberseedProjectile
	host.add_child(shot)
	shot.global_position = global_position + facing_4 * (96.0 if use_hero_v2 else 60.0)
	shot.launch(facing_4, item)
	Game.play_sfx(item.use_sound if item.use_sound != null else USE_ITEM_SFX)


# --- Damage ------------------------------------------------------------------

func is_invulnerable() -> bool:
	return _invulnerable_left > 0.0 or _locked or _defeated


## Takes damage in half-heart units from a hit centred at from_pos. Starts a
## short knockback and blinking invulnerability. At 0 health the hero restarts
## through Game.respawn_after_defeat().
func take_damage(amount: int, from_pos: Vector2 = Vector2.INF) -> void:
	if amount <= 0 or is_invulnerable() or DebugMode.infinite_health:
		return
	var left := Game.damage_player(amount)
	Game.play_sfx(HURT_SFX)
	damaged.emit(amount)
	if state == State.ATTACK:
		_change_state(State.IDLE)
	var away := -facing_4
	if from_pos != Vector2.INF and from_pos != global_position:
		away = (global_position - from_pos).normalized()
	_knockback_velocity = away * hurt_knockback_speed
	_knockback_left = hurt_knockback_time
	_invulnerable_left = invulnerable_time
	if left <= 0:
		_on_defeated()


func _update_hurt_timers(delta: float) -> void:
	if _invulnerable_left <= 0.0:
		return
	_invulnerable_left = maxf(_invulnerable_left - delta, 0.0)
	if _sprite != null:
		# Blink about 15 times a second, then end fully visible.
		_sprite.visible = _invulnerable_left <= 0.0 or int(_invulnerable_left * 15.0) % 2 == 0


func _on_defeated() -> void:
	if _defeated:
		return
	_defeated = true
	_knockback_left = 0.0
	velocity = Vector2.ZERO
	if _sprite != null:
		_sprite.visible = true
		_sprite.stop()
		var t := create_tween()
		t.tween_property(_sprite, "modulate", Color(1.0, 0.3, 0.3, 0.0), 0.6)
		t.tween_callback(Game.respawn_after_defeat.bind(self))
	else:
		Game.respawn_after_defeat(self)


# --- Ledge hop ---------------------------------------------------------------

## Moves the hero to target in a short hop that ignores collision. Input is
## ignored until the hop ends. Emits hop_finished.
func hop_to(target: Vector2, duration: float = 0.3, height: float = 48.0) -> void:
	if _locked or _defeated:
		return
	_locked = true
	if state == State.ATTACK:
		_change_state(State.IDLE)
	velocity = Vector2.ZERO
	var t := create_tween()
	t.tween_property(self, "global_position", target, duration)
	if _sprite != null:
		var base_y := _sprite.position.y
		var up := create_tween()
		up.tween_property(_sprite, "position:y", base_y - height, duration * 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		up.tween_property(_sprite, "position:y", base_y, duration * 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(_end_hop)


func is_hopping() -> bool:
	return _locked


func _end_hop() -> void:
	_locked = false
	hop_finished.emit()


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
	var dir := _facing_name()
	var anim_name: StringName = StringName("%s_%s" % [base, dir])
	if use_hero_v2 and not _sprite.sprite_frames.has_animation(anim_name):
		anim_name = StringName("attack_%s" % dir)
	_update_sprite_flip(anim_name)
	if _sprite.sprite_frames.has_animation(anim_name):
		if _sprite.animation != anim_name or not _sprite.is_playing():
			_sprite.play(anim_name)
		if use_hero_v2:
			# Mixed cell sizes: 192 walk/idle cells and 336 slash cells share the feet anchor.
			_sprite.offset = HeroV2.sprite_offset_for(anim_name)


# --- Action stubs ----------------------------------------------------------

## Live debug: resize the sword hitbox without changing the rest of the swing.
func apply_hitbox_scale(scale: float) -> void:
	var next := clampf(scale, 0.25, 3.0)
	if is_equal_approx(next, _hitbox_scale):
		return
	_hitbox_scale = next
	if _hitbox_shape == null:
		return
	var rect := _hitbox_shape.shape as RectangleShape2D
	if rect == null:
		return
	if not rect.resource_local_to_scene:
		rect = rect.duplicate() as RectangleShape2D
		rect.resource_local_to_scene = true
		_hitbox_shape.shape = rect
	rect.size = _base_sword_size * next
	_hitbox_shape.position = _base_sword_offset * next


func _store_sword_hitbox() -> void:
	if _hitbox_shape == null:
		return
	var rect := _hitbox_shape.shape as RectangleShape2D
	if rect != null:
		_base_sword_size = rect.size
	_base_sword_offset = _hitbox_shape.position


func _capture_legacy_art() -> void:
	# The scene now stores the v2 art. Keep the old sheet and sizes for the flag.
	_legacy_frames = LEGACY_FRAMES
	_legacy_sprite_offset = Vector2(0, -48)
	_legacy_body_size = Vector2(60, 36)
	_legacy_body_offset = Vector2(0, 30)
	_legacy_sword_size = Vector2(84, 120)
	_legacy_sword_offset = Vector2(66, 0)
	_legacy_swing_duration = swing_duration


func _apply_hero_art() -> void:
	if use_hero_v2:
		if _sprite != null:
			var baked := load(HeroV2.FRAMES_PATH) as SpriteFrames
			_sprite.sprite_frames = baked if baked != null else HeroV2.build_sprite_frames()
			_sprite.scale = Vector2(HeroV2.SCALE, HeroV2.SCALE)
			_sprite.offset = HeroV2.SPRITE_OFFSET
			_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var body: Dictionary = HeroV2.body_box()
		_set_body_shape(body.size, body.offset)
		var hurt: Dictionary = HeroV2.hurtbox()
		_set_hurtbox_shape(hurt.size, hurt.offset)
		_set_sword_shape(HeroV2.HITBOX_DOWN.size, HeroV2.HITBOX_DOWN.offset)
	else:
		if _sprite != null:
			_sprite.sprite_frames = _legacy_frames
			_sprite.scale = Vector2(6, 6)
			_sprite.offset = _legacy_sprite_offset
			_sprite.flip_h = false
		_set_body_shape(_legacy_body_size, _legacy_body_offset)
		_set_sword_shape(_legacy_sword_size, _legacy_sword_offset)
		swing_duration = _legacy_swing_duration
	_update_sprite_flip()


func _set_body_shape(size: Vector2, offset: Vector2) -> void:
	if _body_shape == null:
		return
	var rect := _body_shape.shape as RectangleShape2D
	if rect == null:
		return
	if not rect.resource_local_to_scene:
		rect = rect.duplicate() as RectangleShape2D
		rect.resource_local_to_scene = true
		_body_shape.shape = rect
	rect.size = size
	_body_shape.position = offset


func _set_hurtbox_shape(size: Vector2, offset: Vector2) -> void:
	if _hurtbox_shape == null:
		return
	var rect := _hurtbox_shape.shape as RectangleShape2D
	if rect == null:
		return
	if not rect.resource_local_to_scene:
		rect = rect.duplicate() as RectangleShape2D
		rect.resource_local_to_scene = true
		_hurtbox_shape.shape = rect
	rect.size = size
	_hurtbox_shape.position = offset


func _set_sword_shape(size: Vector2, offset: Vector2) -> void:
	if _hitbox_shape == null:
		return
	var rect := _hitbox_shape.shape as RectangleShape2D
	if rect == null:
		return
	if not rect.resource_local_to_scene:
		rect = rect.duplicate() as RectangleShape2D
		rect.resource_local_to_scene = true
		_hitbox_shape.shape = rect
	rect.size = size
	_hitbox_shape.position = offset
	_base_sword_size = size
	_base_sword_offset = offset


func _apply_v2_sword_hitbox() -> void:
	var frame := _sprite.frame if _sprite != null else 0
	var box: Dictionary = HeroV2.sword_box(facing_4, frame)
	_set_sword_shape(box.size, box.offset)
	if not is_equal_approx(_hitbox_scale, 1.0):
		var saved := _hitbox_scale
		_hitbox_scale = 1.0
		apply_hitbox_scale(saved)


func _sync_v2_sword_hitbox() -> void:
	if _sprite == null or _hitbox_shape == null:
		return
	# Per-frame box from data/hitboxes.json; active on frames 1-4, off on recovery.
	var box: Dictionary = HeroV2.sword_box(facing_4, _sprite.frame)
	var rect := _hitbox_shape.shape as RectangleShape2D
	if rect != null and (rect.size != (box.size as Vector2) * _hitbox_scale or _hitbox_shape.position != (box.offset as Vector2) * _hitbox_scale):
		_apply_v2_sword_hitbox()
	_hitbox_shape.disabled = not bool(box.active)



func _sync_hammer_hitbox() -> void:
	if _hammer_shape == null:
		return
	var frame := _swing_sprite.frame if _swing_sprite != null else 0
	var box := HeroV2.hammer_box(facing_4, frame)
	var rect := RectangleShape2D.new()
	rect.size = box.size
	_hammer_shape.shape = rect
	_hammer_shape.position = box.offset
	_hammer_shape.disabled = not bool(box.active)

func _update_sprite_flip(anim_name: StringName = &"") -> void:
	if _sprite == null:
		return
	if anim_name == &"":
		anim_name = _sprite.animation
	_sprite.flip_h = use_hero_v2 and HeroV2.sprite_flip_for(anim_name, facing_4)


## Places the hero on a doorway arrival and faces them into the room.
func arrive(at: Vector2, face: Vector2) -> void:
	position = at
	if face != Vector2.ZERO:
		facing = face
		facing_4 = face
	_play_animation("idle")
	_update_sprite_flip()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not event.is_echo():
		_interact_pressed = true


func _on_interact() -> void:
	var space := get_world_2d().direct_space_state
	var circle := CircleShape2D.new()
	circle.radius = INTERACT_REACH
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = global_transform
	query.collision_mask = 1
	query.collide_with_bodies = true
	query.collide_with_areas = false
	var best: Object = null
	var best_dist := INF
	for hit in space.intersect_shape(query, 16):
		var body: Object = hit.get("collider")
		if body == null or body == self or not body.has_method("interact"):
			continue
		var dist := global_position.distance_to((body as Node2D).global_position)
		if dist < best_dist:
			best = body
			best_dist = dist
	if best != null:
		best.interact(self)
	interacted.emit(facing_4)
