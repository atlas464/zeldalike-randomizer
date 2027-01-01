class_name Door
extends StaticBody2D
## A walk-through doorway. If required_item is set, the doorway stays blocked
## until that item-table entry has been collected. If requires_small_key is set,
## touching it spends one small key and unlocks it for the rest of the run.
## The door never checks names.
##
## The Sense area sits on the door itself, so it covers exactly the doorway
## opening (192x96, two tiles wide by the one-tile wall). It used to sit 60 px
## into the room, so walking along the wall could trigger it. A door only
## reacts when the hero is moving into it in its outward direction.

const UNLOCK_SFX := preload("res://assets/audio/sfx/sfx_key_unlock.wav")
const DENIED_SFX := preload("res://assets/audio/sfx/sfx_ui_cancel.ogg")
## Pause after a key is spent before the hero walks through.
const UNLOCK_DELAY := 0.25

## Path, not a PackedScene, so rooms can link to each other without a load cycle
## that leaves the return door's target empty.
@export_file("*.tscn") var target_scene_path: String = ""
@export var arrival_marker: String = ""
@export var arrival_facing: Vector2 = Vector2.ZERO
@export var required_item: ItemData
@export var show_sprite: bool = true
## When true, the door stays shut until one small key is spent on it.
@export var requires_small_key: bool = false
## Saved unlock id. Empty uses "room scene path#node name".
@export var door_id: String = ""
## The same doorway seen from the neighbouring room. Unlocked together.
@export var paired_door_id: String = ""
## Dungeon whose small keys or boss key this door checks.
## Empty uses Game.current_dungeon_id.
@export var dungeon_id: String = ""
## Shown when the hero walks into a door that has no destination yet.
@export var closed_message: String = ""

var _open: bool = true
var _busy: bool = false
var _sealed: bool = false
var _denied_cooldown: float = 0.0

@onready var _block: CollisionShape2D = $Block
@onready var _sprite: Sprite2D = $Sprite2D
@onready var _lock: Sprite2D = get_node_or_null("Lock") as Sprite2D
@onready var _sense: Area2D = $Sense


func _ready() -> void:
	if _sprite != null:
		_sprite.visible = show_sprite
	_apply_lock(_is_open_now())


func _physics_process(_delta: float) -> void:
	if _busy:
		return
	for body in _sense.get_overlapping_bodies():
		var player := body as Player
		if player != null and is_moving_into(player):
			_on_sense_body_entered(player)
			return


## Outward direction of this doorway: through the wall, away from the room.
func outward() -> Vector2:
	return -global_transform.y.normalized()


## True when the hero is pushing into this doorway along its outward direction.
func is_moving_into(player: Player) -> bool:
	var out := outward()
	if player.move_input.dot(out) <= 0.5:
		return false
	return player.facing_4.dot(out) > 0.3


func _process(delta: float) -> void:
	_denied_cooldown = maxf(_denied_cooldown - delta, 0.0)
	if _busy or (required_item == null and not requires_small_key and not _sealed):
		return
	var passable := _is_open_now() and not _sealed
	if passable != _open:
		_apply_lock(_is_open_now())


## The id this door saves its unlock under.
func get_door_id() -> String:
	return door_id if door_id != "" else Game.node_key(self)


func is_key_locked() -> bool:
	return requires_small_key and not Game.is_door_unlocked(get_door_id())


func _is_open_now() -> bool:
	return not is_key_locked() and Game.meets_requirement(required_item, dungeon_id)


## Fight rooms close a door without spending a key. A sealed door stays shut
## until set_sealed(false), even if its key or item requirement is already met.
func set_sealed(sealed: bool) -> void:
	_sealed = sealed
	_apply_lock(_is_open_now())


func _apply_lock(open_now: bool) -> void:
	var passable := open_now and not _sealed
	_open = passable
	_block.set_deferred("disabled", passable)
	if _sprite != null and _sprite.visible:
		_sprite.frame = 1 if passable else 0
	if _lock != null:
		_lock.visible = show_sprite and is_key_locked() and not _sealed


func _on_sense_body_entered(body: Node) -> void:
	if _busy or _sealed or not body is Player:
		return
	if is_key_locked():
		_try_unlock(body as Player)
		return
	if target_scene_path == "":
		_show_closed_message()
		return
	if not Game.meets_requirement(required_item, dungeon_id):
		return
	_go_through(body as Player)


## Spends a small key on this door, then lets the hero through if still here.
func _try_unlock(player: Player) -> void:
	if not Game.spend_small_key(dungeon_id):
		if _denied_cooldown <= 0.0:
			_denied_cooldown = 0.6
			Game.play_sfx(DENIED_SFX)
		return
	Game.unlock_door(get_door_id())
	Game.unlock_door(paired_door_id)
	Game.play_sfx(UNLOCK_SFX)
	_apply_lock(_is_open_now())
	# Direct calls (tests) keep the old behaviour; a hero who walked in must
	# still be pushing into the doorway after the pause.
	var walked_in := player.move_input != Vector2.ZERO
	if not _open or target_scene_path == "":
		return
	_busy = true
	await get_tree().create_timer(UNLOCK_DELAY).timeout
	if is_instance_valid(player) and _sense.overlaps_body(player) and (not walked_in or is_moving_into(player)):
		_busy = false
		_go_through(player)
	else:
		_busy = false


func _show_closed_message() -> void:
	if closed_message == "":
		return
	var overlay := get_node_or_null("/root/HeldItemOverlay")
	if overlay != null and overlay.has_method("show_notice"):
		overlay.show_notice(closed_message)


func _go_through(player: Player) -> void:
	_busy = true
	Game.remember_equipment(player)
	Game.arrival_marker = arrival_marker
	Game.arrival_facing = arrival_facing
	get_tree().call_deferred("change_scene_to_file", target_scene_path)
