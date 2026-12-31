class_name ChannelReceiver
extends Node
## Linked channel circuit receiver. When the watched channel flag is set,
## this room's local braziers light and linked gates open.

@export var flag_id: String = ""
@export var gate_paths: Array[NodePath] = []
@export var brazier_paths: Array[NodePath] = []


func _ready() -> void:
	if flag_id != "" and Game.has_flag(flag_id):
		_apply()


func _apply() -> void:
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
