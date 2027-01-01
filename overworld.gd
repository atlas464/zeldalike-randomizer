extends "res://room.gd"
## Ember Clearing: twelve clock-face entrances driven by OverworldEntrances.

const LABEL_COLOR := Color(0.96, 0.94, 0.88)
## Same as the door block: the 192x96 entrance footprint (two tiles wide).
const SENSE_SIZE := Vector2(192, 96)


func _ready() -> void:
	# Place clock doors and return markers before room.gd reads the arrival marker.
	_apply_entrances()
	super()
	_ensure_label_layer()
	var player := get_node_or_null("Player") as Node2D
	if player != null:
		player.z_index = 2


func _ensure_label_layer() -> void:
	var labels := get_node_or_null("ClockLabels") as Node2D
	if labels == null:
		labels = Node2D.new()
		labels.name = "ClockLabels"
		add_child(labels)
	labels.z_index = 1
	if not labels.draw.is_connected(_draw_labels):
		labels.draw.connect(_draw_labels)
	labels.queue_redraw()


func _draw_labels() -> void:
	var labels := get_node_or_null("ClockLabels") as Node2D
	if labels == null:
		return
	for entry in OverworldEntrances.ENTRANCES:
		var hour := int(entry.get("hour", 0))
		var label := str(entry.get("label", ""))
		if hour <= 0 or label == "":
			continue
		PixelFont.draw_text(labels, OverworldEntrances.label_origin(hour, label), label, LABEL_COLOR)


func _apply_entrances() -> void:
	for entry in OverworldEntrances.ENTRANCES:
		var hour := int(entry.get("hour", 0))
		var door := get_node_or_null(str(entry.get("door", ""))) as Door
		if door == null or hour <= 0:
			continue
		door.position = OverworldEntrances.door_position(hour)
		door.rotation = OverworldEntrances.door_rotation(hour)
		door.target_scene_path = str(entry.get("target_scene_path", ""))
		door.arrival_marker = str(entry.get("arrival_marker", ""))
		door.arrival_facing = Vector2.UP
		door.show_sprite = false
		door.closed_message = OverworldEntrances.CLOSED_MESSAGE if OverworldEntrances.is_closed(entry) else ""
		_prepare_open_field_door(door)
		var marker_name := str(entry.get("return_marker", ""))
		if marker_name == "":
			continue
		var marker := get_node_or_null(marker_name) as Node2D
		if marker != null:
			marker.position = OverworldEntrances.return_position(hour)


func _prepare_open_field_door(door: Door) -> void:
	var sprite := door.get_node_or_null("Sprite2D") as Sprite2D
	if sprite != null:
		sprite.visible = false
	var backstop := door.get_node_or_null("Backstop") as CollisionShape2D
	if backstop != null:
		backstop.disabled = true
	var sense_shape := door.get_node_or_null("Sense/CollisionShape2D") as CollisionShape2D
	if sense_shape == null:
		return
	var rect := sense_shape.shape as RectangleShape2D
	if rect == null:
		return
	var resized := rect.duplicate() as RectangleShape2D
	resized.size = SENSE_SIZE
	sense_shape.shape = resized
