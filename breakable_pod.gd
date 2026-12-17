class_name BreakablePod
extends StaticBody2D
## A pod that breaks from a sword or item hit, or from fire. It drops one
## random entry from its pool (a heart, a currency shard, or nothing). The odds
## and the entries are data on the node. Pods refill when the room reloads.

const BREAK_SFX := preload("res://assets/audio/sfx/sfx_hit_light.ogg")
const DROP_SCENE := preload("res://pickup_drop.tscn")

signal broken

@export var heart_drop: ItemData = preload("res://items/heart_drop.tres")
@export var currency_drop: ItemData = preload("res://items/currency_shard.tres")
## Chance (0-1) to drop heart_drop.
@export_range(0.0, 1.0) var heart_chance: float = 0.3
## Chance (0-1) to drop currency_drop. What is left drops nothing.
@export_range(0.0, 1.0) var currency_chance: float = 0.45

var is_broken: bool = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _hurt: CollisionShape2D = $Hurtbox/CollisionShape2D


## Any damaging hit breaks the pod (sword, melee item, arrow, fire).
func take_damage(_amount: int, _from_dir: Vector2 = Vector2.ZERO, _source: ItemData = null) -> void:
	smash()


func ignite() -> void:
	smash()


func smash() -> void:
	if is_broken:
		return
	is_broken = true
	_shape.set_deferred("disabled", true)
	_hurt.set_deferred("disabled", true)
	_sprite.frame = 1
	Game.play_sfx(BREAK_SFX)
	var drop := roll_drop()
	if drop != null:
		call_deferred("_spawn_drop", drop)
	broken.emit()
	var t := create_tween()
	t.tween_interval(0.25)
	t.tween_property(_sprite, "modulate:a", 0.0, 0.2)


## Picks the drop: heart, currency, or null.
func roll_drop() -> ItemData:
	var roll := randf()
	if roll < heart_chance:
		return heart_drop
	if roll < heart_chance + currency_chance:
		return currency_drop
	return null


func _spawn_drop(item: ItemData) -> void:
	var host := get_parent()
	if host == null:
		return
	var drop := DROP_SCENE.instantiate() as PickupDrop
	drop.item = item
	drop.position = position
	host.add_child(drop)
