extends Control

var active := false
var start_point := Vector2.ZERO
var end_point := Vector2.ZERO

func begin(screen_point: Vector2) -> void:
	active = true
	start_point = screen_point
	end_point = screen_point
	queue_redraw()

func update_end(screen_point: Vector2) -> void:
	end_point = screen_point
	queue_redraw()

func finish() -> Rect2:
	active = false
	queue_redraw()
	return get_rect_value()

func cancel() -> void:
	active = false
	queue_redraw()

func get_rect_value() -> Rect2:
	return Rect2(start_point, end_point - start_point).abs()

func _draw() -> void:
	if not active:
		return
	var rectangle := get_rect_value()
	draw_rect(rectangle, Color(0.45, 0.78, 0.95, 0.18), true)
	draw_rect(rectangle, Color(0.65, 0.9, 1.0, 0.95), false, 2.0)
