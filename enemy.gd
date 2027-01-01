class_name Enemy
extends CharacterBody2D
## Simple test enemy (slime). Sits still, takes damage from the sword via its
## Hurtbox, gets knocked back and flashes on hit, and dies at 0 health.
## Touching the hero deals contact_damage (half-heart units). Subclasses keep
## this because it runs in _process, which they do not override.

## Emitted after taking damage.
signal health_changed(current: int, maximum: int)
## Emitted when health reaches 0, before the death animation.
signal died

@export var max_health: int = 3
## Initial knockback speed when hit, in pixels per second.
@export var knockback_speed: float = 840.0
## How fast knockback slows down, in pixels per second squared.
@export var knockback_friction: float = 5400.0
## Damage dealt to the hero on touch, in half-heart units. 0 disables it.
@export var contact_damage: int = 1

var health: int = 0
var is_dead: bool = false

const DEATH_SFX := preload("res://assets/audio/sfx/sfx_enemy_death.ogg")

var _flash_tween: Tween
var _contact: Area2D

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
	_build_contact_area()
	_pips.max_value = max_health
	_pips.value = health
	_sprite.play(&"idle")


func _process(_delta: float) -> void:
	if is_dead or contact_damage <= 0 or _contact == null:
		return
	for area in _contact.get_overlapping_areas():
		var player := PlayerHurtbox.player_of(area)
		if player != null and not player.is_invulnerable():
			player.take_damage(contact_damage, global_position)


## Builds a player-sensing area from the hurtbox shape, a little larger so the
## hero's body (which the enemy body blocks) still overlaps it on touch.
func _build_contact_area() -> void:
	_contact = Area2D.new()
	_contact.name = "ContactDamage"
	_contact.collision_layer = 0
	# Tests the hero's hurtbox (layer 6), not the solid body.
	_contact.collision_mask = PlayerHurtbox.LAYER
	_contact.monitorable = false
	var shape := CollisionShape2D.new()
	shape.position = (_hurtbox_shape.get_parent() as Node2D).position + _hurtbox_shape.position
	var src := _hurtbox_shape.shape as RectangleShape2D
	if src != null:
		var rect := RectangleShape2D.new()
		rect.size = src.size
		shape.shape = rect
	else:
		shape.shape = _hurtbox_shape.shape
	_contact.add_child(shape)
	add_child(_contact)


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
	if _contact != null:
		_contact.set_deferred("monitoring", false)
	var atk := get_node_or_null("AttackHitbox") as EnemyAttackBox
	if atk != null:
		atk.set_active(false)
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
