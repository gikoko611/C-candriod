extends Node3D
class_name RTSCameraController

@export var pan_speed := 28.0
@export var edge_margin := 18.0
@export var min_zoom := 14.0
@export var max_zoom := 48.0
@export var map_limit := 72.0

var touches: Dictionary = {}
var middle_dragging := false
var target_position := Vector3.ZERO

@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
	target_position = global_position

func _process(delta: float) -> void:
	var input_vector := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input_vector.length() > 0.0:
		_pan_screen(input_vector * pan_speed * delta)
	if not DisplayServer.is_touchscreen_available():
		var mouse := get_viewport().get_mouse_position()
		var size := get_viewport().get_visible_rect().size
		var edge := Vector2.ZERO
		if mouse.x < edge_margin:
			edge.x -= 1.0
		elif mouse.x > size.x - edge_margin:
			edge.x += 1.0
		if mouse.y < edge_margin:
			edge.y -= 1.0
		elif mouse.y > size.y - edge_margin:
			edge.y += 1.0
		if edge != Vector2.ZERO:
			_pan_screen(edge.normalized() * pan_speed * delta)
	global_position = global_position.lerp(target_position, minf(1.0, delta * 10.0))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_zoom(-3.0)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_zoom(3.0)
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			middle_dragging = event.pressed
	elif event is InputEventMouseMotion and middle_dragging:
		_pan_screen(event.relative * 0.045)
	elif event is InputEventScreenTouch:
		if event.pressed:
			touches[event.index] = event.position
		else:
			touches.erase(event.index)
	elif event is InputEventScreenDrag:
		var previous_positions := touches.duplicate()
		touches[event.index] = event.position
		if touches.size() >= 2:
			var ids := touches.keys()
			var first_id = ids[0]
			var second_id = ids[1]
			var current_a: Vector2 = touches[first_id]
			var current_b: Vector2 = touches[second_id]
			var previous_a: Vector2 = previous_positions.get(first_id, current_a)
			var previous_b: Vector2 = previous_positions.get(second_id, current_b)
			var previous_distance := previous_a.distance_to(previous_b)
			var current_distance := current_a.distance_to(current_b)
			_zoom((previous_distance - current_distance) * 0.035)
			var centroid_delta := ((current_a + current_b) - (previous_a + previous_b)) * 0.5
			_pan_screen(centroid_delta * 0.035)
			var previous_angle := previous_a.angle_to_point(previous_b)
			var current_angle := current_a.angle_to_point(current_b)
			rotation.y += angle_difference(previous_angle, current_angle) * 0.45

func _pan_screen(screen_delta: Vector2) -> void:
	var right := global_transform.basis.x
	var forward := -global_transform.basis.z
	right.y = 0.0
	forward.y = 0.0
	right = right.normalized()
	forward = forward.normalized()
	target_position += right * screen_delta.x + forward * screen_delta.y
	target_position.x = clampf(target_position.x, -map_limit, map_limit)
	target_position.z = clampf(target_position.z, -map_limit, map_limit)

func _zoom(amount: float) -> void:
	camera.position.z = clampf(camera.position.z + amount, min_zoom, max_zoom)
	camera.position.y = clampf(camera.position.y + amount * 0.65, min_zoom * 0.65, max_zoom * 0.65)

func rotate_camera(amount: float) -> void:
	rotation.y += amount

func set_target(world_position: Vector3) -> void:
	target_position.x = clampf(world_position.x, -map_limit, map_limit)
	target_position.z = clampf(world_position.z, -map_limit, map_limit)

func get_camera() -> Camera3D:
	return camera
