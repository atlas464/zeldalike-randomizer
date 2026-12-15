class_name FloorSwitch
extends StaticBody2D
## A pedestal that smashes only when struck by required_item (the hammer entry).
## Smashing it reveals the boss key. Sword swings do not count.

@export var required_item: ItemData

var smashed: bool = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _hurt: CollisionShape2D = $Hurtbox/CollisionShape2D


func _ready() -> void:
	if Game.switch_smashed:
		_set_smashed()


func take_damage(_amount: int, _from_dir: Vector2 = Vector2.ZERO, source: ItemData = null) -> void:
	if smashed or not Game.same_item(source, required_item):
		return
	Game.switch_smashed = true
	_set_smashed()
	for node in get_tree().get_nodes_in_group("boss_key"):
		if node.has_method("reveal"):
			node.reveal()


func _set_smashed() -> void:
	smashed = true
	_sprite.frame = 1
	_hurt.set_deferred("disabled", true)
