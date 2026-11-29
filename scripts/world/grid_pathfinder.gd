extends Node
class_name GridPathfinder

const GRID_WIDTH := 80
const GRID_HEIGHT := 80
const CELL_SIZE := 2.0
const WORLD_ORIGIN := Vector2(-80.0, -80.0)

var grid := AStarGrid2D.new()

func _ready() -> void:
	grid.region = Rect2i(0, 0, GRID_WIDTH, GRID_HEIGHT)
	grid.cell_size = Vector2(CELL_SIZE, CELL_SIZE)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()

func world_to_cell(world_position: Vector3) -> Vector2i:
	return Vector2i(
		floori((world_position.x - WORLD_ORIGIN.x) / CELL_SIZE),
		floori((world_position.z - WORLD_ORIGIN.y) / CELL_SIZE)
	)

func cell_to_world(cell: Vector2i) -> Vector3:
	return Vector3(
		WORLD_ORIGIN.x + (float(cell.x) + 0.5) * CELL_SIZE,
		0.15,
		WORLD_ORIGIN.y + (float(cell.y) + 0.5) * CELL_SIZE
	)

func is_cell_inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < GRID_WIDTH and cell.y < GRID_HEIGHT

func find_path(from_world: Vector3, to_world: Vector3) -> PackedVector3Array:
	var from_cell := world_to_cell(from_world)
	var to_cell := world_to_cell(to_world)
	if not is_cell_inside(from_cell) or not is_cell_inside(to_cell):
		return PackedVector3Array([to_world])
	if grid.is_point_solid(from_cell):
		from_cell = _nearest_open_cell(from_cell)
	if grid.is_point_solid(to_cell):
		to_cell = _nearest_open_cell(to_cell)
	var id_path := grid.get_id_path(from_cell, to_cell, true)
	var result := PackedVector3Array()
	for cell in id_path:
		result.append(cell_to_world(cell))
	if result.is_empty():
		result.append(to_world)
	else:
		result[result.size() - 1] = Vector3(to_world.x, 0.15, to_world.z)
	return result

func set_solid_area(world_position: Vector3, radius: float, solid: bool = true) -> void:
	var center := world_to_cell(world_position)
	var cell_radius := ceili(radius / CELL_SIZE)
	for x in range(center.x - cell_radius, center.x + cell_radius + 1):
		for y in range(center.y - cell_radius, center.y + cell_radius + 1):
			var cell := Vector2i(x, y)
			if is_cell_inside(cell):
				grid.set_point_solid(cell, solid)

func is_area_open(world_position: Vector3, radius: float) -> bool:
	var center := world_to_cell(world_position)
	var cell_radius := ceili(radius / CELL_SIZE)
	for x in range(center.x - cell_radius, center.x + cell_radius + 1):
		for y in range(center.y - cell_radius, center.y + cell_radius + 1):
			var cell := Vector2i(x, y)
			if not is_cell_inside(cell) or grid.is_point_solid(cell):
				return false
	return true

func _nearest_open_cell(origin: Vector2i) -> Vector2i:
	for radius in range(1, 8):
		for x in range(origin.x - radius, origin.x + radius + 1):
			for y in range(origin.y - radius, origin.y + radius + 1):
				var candidate := Vector2i(x, y)
				if is_cell_inside(candidate) and not grid.is_point_solid(candidate):
					return candidate
	return origin
