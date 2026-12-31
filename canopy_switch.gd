class_name CanopySwitch
extends Node2D
## Counterweight Switch ring. The Vine Whip pulls it from across the gap.
## Pulled state is saved on Game.canopy_switch_pulled and stays pulled.

const PULL_SFX := preload("res://assets/audio/sfx/sfx_interact.ogg")

@onready var _art: Sprite2D = $Art


func _ready() -> void:
	add_to_group("whip_pullables")
	_paint()


func try_pull(player: Player) -> bool:
	if player == null or Game.canopy_switch_pulled:
		return false
	var whip := player.item_slot as ItemData
	if whip == null or not whip.vine_whip:
		return false
	Game.canopy_switch_pulled = true
	Game.play_sfx(PULL_SFX)
	_paint()
	get_tree().call_group("hanging_bridges", "refresh")
	return true


func _paint() -> void:
	if _art == null:
		return
	_art.region_rect = Rect2(96, 32, 16, 16) if Game.canopy_switch_pulled else Rect2(80, 32, 16, 16)
