extends Node
## Seals doors while a fighter is alive, then opens them and reveals the
## reward chest when it dies. Reloading a cleared fight reveals the chest
## immediately. The chest stays hidden, and its body disabled, until then.
## The chest looks up its contents by check ID (see chest.gd).

@export var fighter_path: NodePath
@export var door_paths: Array[NodePath] = []
@export var reward_path: NodePath


func _ready() -> void:
	var fighter := get_node_or_null(fighter_path)
	var cleared := fighter == null or Game.is_defeated(fighter)
	if fighter != null and fighter.get("is_dead") == true:
		cleared = true
	if cleared:
		_set_sealed(false)
		_reveal_reward()
		return
	_set_sealed(true)
	if fighter.has_signal("died"):
		fighter.died.connect(_on_died)


func _on_died() -> void:
	_set_sealed(false)
	_reveal_reward()


func _set_sealed(sealed: bool) -> void:
	for path in door_paths:
		var door := get_node_or_null(path) as Door
		if door != null:
			door.set_sealed(sealed)


func _reveal_reward() -> void:
	if reward_path.is_empty():
		return
	var chest := get_node_or_null(reward_path) as CanvasItem
	if chest == null:
		return
	chest.visible = true
	var shape := chest.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape != null:
		shape.disabled = false
