class_name Enemy
extends CharacterBody2D
## Simple test enemy (slime). Sits still, takes damage from the sword via its
## Hurtbox, gets knocked back and flashes on hit, and dies at 0 health.

## Emitted after taking damage.
signal health_changed(current: int, maximum: int)
## Emitted when health reaches 0, before the death animation.
signal died

@export var max_health: int = 3
## Initial knockback speed when hit, in pixels per second.
@export var knockback_speed: float = 140.0
## How fast knockback slows down, in pixels per second squared.
@export var knockback_friction: float = 900.0

var health: int = 0
var is_dead: bool = false

const DEATH_SFX := preload("res://assets/audio/sfx/sfx_enemy_death.ogg")

var _flash_tween: Tween

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _pips: HealthPips = $HealthPips
@onready var _body_shape: CollisionShape2D = $CollisionShape2D
@onready var _hurtbox_shape: CollisionShape2D = $Hurtbox/CollisionShape2D
@onready var _hit_sfx: AudioStreamPlayer = $HitSfx


func _ready() -> void:
	if Game.is_defeated(self):
		is_dead = true
		visible = false
		set_physics_process(false)
		_body_shape.disabled = true
		_hurtbox_shape.disabled = true
		queue_free()
		return
	health = max_health
	_pips.max_value = max_health
	_pips.value = health
	_sprite.play(&"idle")


func _physics_process(delta: float) -> void:
	if velocity != Vector2.ZERO:
		velocity = velocity.move_toward(Vector2.ZERO, knockback_friction * delta)
		move_and_slide()


## Called by the player's sword (source is null) or a melee item (source is that
## item-table entry). from_dir is the direction the hit came from, used for knockback.
func take_damage(amount: int, from_dir: Vector2 = Vector2.ZERO, _source: ItemData = null) -> void:
	if is_dead or amount <= 0:
		return
	health = maxi(health - amount, 0)
	_pips.value = health
	health_changed.emit(health, max_health)
	if health == 0:
		_die()
		return
	_play_hit_sfx()
	velocity = from_dir.normalized() * knockback_speed
	_hit_flash()


func _play_hit_sfx() -> void:
	if _hit_sfx.stream == null:
		return
	_hit_sfx.pitch_scale = randf_range(0.94, 1.08)
	_hit_sfx.play()


func _hit_flash() -> void:
	if _flash_tween != null:
		_flash_tween.kill()
	_sprite.modulate = Color(1.0, 0.3, 0.3)
	_flash_tween = create_tween()
	_flash_tween.tween_property(_sprite, "modulate", Color.WHITE, 0.15)


func _die() -> void:
	is_dead = true
	Game.mark_defeated(self)
	Game.play_sfx(DEATH_SFX)
	velocity = Vector2.ZERO
	_body_shape.set_deferred("disabled", true)
	_hurtbox_shape.set_deferred("disabled", true)
	_pips.hide()
	died.emit()
	if _flash_tween != null:
		_flash_tween.kill()
	_sprite.stop()
	# Death: blink a few times, then shrink away, then leave the scene.
	var t: Tween = create_tween()
	for i in 3:
		t.tween_property(_sprite, "modulate", Color(1.0, 1.0, 1.0, 0.2), 0.05)
		t.tween_property(_sprite, "modulate", Color(1.0, 0.4, 0.4, 1.0), 0.05)
	t.tween_property(_sprite, "scale", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(queue_free)
