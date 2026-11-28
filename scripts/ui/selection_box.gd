extends Control

var active := false
var start_position := Vector2.ZERO
var end_position := Vector2.ZERO

func begin(position: Vector2) -> void:
	active = true
	start_position = position
	end_position = position
	queue_redraw()

func update_end(position: Vector2) -> void:
	end_position = position
	queue_redraw()

func finish() -> Rect2:
	active = false
	queue_redraw()
	return get_rect_value()

func cancel() -> void:
	active = false
	queue_redraw()

func get_rect_value() -> Rect2:
	return Rect2(start_position, end_position - start_position).abs()

func _draw() -> void:
	if not active:
		return
	var rectangle := get_rect_value()
	draw_rect(rectangle, Color(0.45, 0.78, 0.95, 0.18), true)
	draw_rect(rectangle, Color(0.65, 0.9, 1.0, 0.95), false, 2.0)
