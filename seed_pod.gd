class_name SeedPod
extends Node2D
## Boss-room seed pod. The Vine Whip pulls it; the burst opens Boughmother's petals.

signal pulled

@export var boss_path: NodePath

var _spent: bool = false

@onready var _art: Sprite2D = $Art


func _ready() -> void:
	add_to_group("whip_pullables")
	add_to_group("boss_seed_pods")


func try_pull(player: Player) -> bool:
	if player == null or _spent:
		return false
	var whip := player.item_slot as ItemData
	if whip == null or not whip.vine_whip:
		return false
	_spent = true
	if _art != null:
		_art.region_rect = Rect2(112, 16, 16, 16)
	pulled.emit()
	var boss := get_node_or_null(boss_path)
	if boss != null and boss.has_method("open_core"):
		boss.open_core()
	return true


func reset_pod() -> void:
	_spent = false
	if _art != null:
		_art.region_rect = Rect2(96, 16, 16, 16)
