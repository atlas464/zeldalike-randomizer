class_name WhipLadder
extends Node2D
## Upper-floor ladder. Starts pulled up. The Vine Whip pulls it down, and
## it stays down. Walking into the lowered ladder changes rooms.

@export_file("*.tscn") var target_scene_path: String = ""
@export var arrival_marker: String = ""
@export var arrival_facing: Vector2 = Vector2.ZERO
## Saved flag. Empty uses d2_ladder_down.
@export var flag_id: String = "d2_ladder_down"

var _busy: bool = false

@onready var _art: Sprite2D = $Art
@onready var _sense: Area2D = $Sense


func _ready() -> void:
	add_to_group("whip_pullables")
	_paint()
	_sense.body_entered.connect(_on_body_entered)


func is_down() -> bool:
	return Game.has_flag(flag_id)


func try_pull(player: Player) -> bool:
	if player == null or is_down():
		return false
	var whip := player.item_slot as ItemData
	if whip == null or not whip.vine_whip:
		return false
	Game.set_flag(flag_id)
	Game.play_sfx(preload("res://assets/audio/sfx/sfx_interact.ogg"))
	_paint()
	return true


func _on_body_entered(body: Node) -> void:
	if _busy or not is_down() or target_scene_path == "":
		return
	var player := body as Player
	if player == null:
		return
	_busy = true
	Game.remember_equipment(player)
	Game.arrival_marker = arrival_marker
	Game.arrival_facing = arrival_facing
	get_tree().call_deferred("change_scene_to_file", target_scene_path)


func _paint() -> void:
	if _art != null:
		_art.visible = is_down()
