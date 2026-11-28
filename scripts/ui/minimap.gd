extends Control

var battlefield: Node
const WORLD_MIN := -80.0
const WORLD_SIZE := 160.0

func setup(owner_battlefield: Node) -> void:
	battlefield = owner_battlefield

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.015, 0.055, 0.06, 0.94), true)
	for line in range(1, 4):
		var ratio := float(line) / 4.0
		draw_line(Vector2(size.x * ratio, 0), Vector2(size.x * ratio, size.y), Color(0.15, 0.3, 0.3, 0.4), 1.0)
		draw_line(Vector2(0, size.y * ratio), Vector2(size.x, size.y * ratio), Color(0.15, 0.3, 0.3, 0.4), 1.0)
	if not is_instance_valid(battlefield):
		return
	for supply in get_tree().get_nodes_in_group("supplies"):
		if is_instance_valid(supply) and supply.remaining > 0:
			draw_circle(_world_to_map(supply.global_position), 3.5, Color("68d391"))
	for building in get_tree().get_nodes_in_group("buildings"):
		if is_instance_valid(building):
			var color := Color("62b6db") if building.team == 0 else Color("ef6b63")
			draw_rect(Rect2(_world_to_map(building.global_position) - Vector2(3, 3), Vector2(6, 6)), color, true)
	for unit in get_tree().get_nodes_in_group("units"):
		if is_instance_valid(unit):
			var color := Color("9bd8f0") if unit.team == 0 else Color("ff938c")
			draw_circle(_world_to_map(unit.global_position), 2.2, color)
	var camera_position: Vector3 = battlefield.get_camera_target()
	var center := _world_to_map(camera_position)
	draw_rect(Rect2(center - Vector2(12, 8), Vector2(24, 16)), Color(1, 1, 1, 0.8), false, 1.5)
	draw_rect(Rect2(Vector2.ZERO, size), Color("9cb7a8"), false, 2.0)

func _gui_input(event: InputEvent) -> void:
	if not is_instance_valid(battlefield):
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		battlefield.set_camera_target(_map_to_world(event.position))
		accept_event()
	elif event is InputEventScreenTouch and event.pressed:
		battlefield.set_camera_target(_map_to_world(event.position))
		accept_event()

func _world_to_map(world: Vector3) -> Vector2:
	return Vector2(
		(world.x - WORLD_MIN) / WORLD_SIZE * size.x,
		(world.z - WORLD_MIN) / WORLD_SIZE * size.y
	)

func _map_to_world(map_position: Vector2) -> Vector3:
	return Vector3(
		WORLD_MIN + (map_position.x / maxf(size.x, 1.0)) * WORLD_SIZE,
		0.0,
		WORLD_MIN + (map_position.y / maxf(size.y, 1.0)) * WORLD_SIZE
	)
