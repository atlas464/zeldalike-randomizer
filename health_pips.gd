class_name HealthPips
extends Node2D
## Draws a row of small health pips (filled = remaining health), centered on this node.

@export var max_value: int = 3:
	set(v):
		max_value = maxi(v, 0)
		value = mini(value, max_value)
		queue_redraw()
@export var value: int = 3:
	set(v):
		value = clampi(v, 0, max_value)
		queue_redraw()

const PIP_SIZE: float = 24.0
const PIP_GAP: float = 6.0
const OUTLINE := Color(0.12, 0.08, 0.08)
const FULL := Color(0.95, 0.2, 0.25)
const EMPTY := Color(0.3, 0.25, 0.28)


func _draw() -> void:
	var total_w: float = max_value * PIP_SIZE + maxf(max_value - 1, 0) * PIP_GAP
	var x: float = -total_w * 0.5
	for i in max_value:
		var r := Rect2(x, -PIP_SIZE * 0.5, PIP_SIZE, PIP_SIZE)
		draw_rect(r, OUTLINE)
		draw_rect(r.grow(-6.0), FULL if i < value else EMPTY)
		x += PIP_SIZE + PIP_GAP
