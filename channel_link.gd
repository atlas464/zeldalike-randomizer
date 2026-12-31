class_name ChannelLink
extends Node
## Linked channel circuit. Lighting the source brazier transmits fire along
## floor channels: the saved flag stays set, linked gates open, and linked
## braziers light. The Emberseed is required to light the source.

@export var source_path: NodePath
@export var flag_id: String = ""
@export var gate_paths: Array[NodePath] = []
@export var brazier_paths: Array[NodePath] = []


func _ready() -> void:
	var source := get_node_or_null(source_path) as Brazier
	if source != null and not source.lit_changed.is_connected(_on_lit):
		source.lit_changed.connect(_on_lit)
	if _is_linked():
		_apply(false)
	elif source != null and source.is_lit:
		_on_lit(true)


func get_flag_id() -> String:
	return flag_id if flag_id != "" else Game.node_key(self)


func _is_linked() -> bool:
	return Game.has_flag(get_flag_id())


func _on_lit(is_lit: bool) -> void:
	if not is_lit or _is_linked():
		return
	Game.set_flag(get_flag_id())
	_apply(true)


func _apply(_animate: bool) -> void:
	for path in gate_paths:
		var gate := get_node_or_null(path)
		if gate != null and gate.has_method("_open_gate"):
			gate.call("_open_gate", false)
		elif gate != null and "is_open" in gate:
			gate.set("is_open", true)
	for path in brazier_paths:
		var brazier := get_node_or_null(path) as Brazier
		if brazier != null and not brazier.is_lit:
			brazier.ignite()
