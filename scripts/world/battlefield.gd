extends Node3D

const UNIT_SCENE := preload("res://scenes/entities/unit.tscn")
const BUILDING_SCENE := preload("res://scenes/entities/building.tscn")
const SUPPLY_SCENE := preload("res://scenes/entities/supply_node.tscn")

const UNIT_CATALOG := {
	"Rifleman": {"cost": 100, "time": 3.0, "from": "Barracks"},
	"Missile Soldier": {"cost": 180, "time": 4.0, "from": "Barracks"},
	"Main Battle Tank": {"cost": 600, "time": 8.0, "from": "War Factory"},
	"Harvester": {"cost": 700, "time": 9.0, "from": "War Factory"},
}

const BUILDING_CATALOG := {
	"Power Plant": {"cost": 500, "time": 8.0},
	"Barracks": {"cost": 400, "time": 7.0},
	"War Factory": {"cost": 1200, "time": 14.0},
	"Defense Tower": {"cost": 650, "time": 9.0},
}

const LONG_PRESS_SECONDS := 0.45
const DRAG_THRESHOLD := 14.0

var credits := {0: 3000, 1: 3000}
var selected_units: Array = []
var selected_building: Node = null
var placing_building := ""
var match_over := false
var elapsed := 0.0
var stats := {"produced": 0, "destroyed": 0, "lost": 0, "built": 0, "collected": 0}

var press_active := false
var press_start := Vector2.ZERO
var press_time := 0.0
var dragging := false
var long_press_fired := false
var active_touch_count := 0

@onready var pathfinder: GridPathfinder = $GridPathfinder
@onready var camera_rig: RTSCameraController = $CameraRig
@onready var entities: Node3D = $Entities
@onready var ai_controller: RTSAIController = $AIController
@onready var selection_box: Control = $HUD/SelectionBox
@onready var minimap: Control = $HUD/Minimap
@onready var credits_label: Label = $HUD/TopBar/HBox/Credits
@onready var power_label: Label = $HUD/TopBar/HBox/Power
@onready var timer_label: Label = $HUD/TopBar/HBox/Timer
@onready var objective_label: Label = $HUD/TopBar/HBox/Objective
@onready var selection_label: Label = $HUD/CommandPanel/VBox/SelectionInfo
@onready var production_panel: VBoxContainer = $HUD/CommandPanel/VBox/Production
@onready var build_panel: VBoxContainer = $HUD/CommandPanel/VBox/Build
@onready var notification_label: Label = $HUD/Notification
@onready var result_panel: PanelContainer = $HUD/ResultPanel
@onready var result_label: Label = $HUD/ResultPanel/VBox/Result
@onready var pause_panel: PanelContainer = $HUD/PausePanel

func _ready() -> void:
	add_to_group("battlefield")
	get_tree().paused = false
	minimap.setup(self)
	_build_map()
	_spawn_starting_forces()
	ai_controller.setup(self, 1, GameState.difficulty)
	_build_command_buttons()
	objective_label.text = "OBJECTIVE: Destroy the enemy Command Center"
	_notify("Mission start. Build Power, Barracks and War Factory. Harvesters collect supply automatically.")
	result_panel.visible = false
	pause_panel.visible = false

func _process(delta: float) -> void:
	if match_over:
		return
	elapsed += delta
	if press_active and not dragging and not long_press_fired:
		press_time += delta
		if press_time >= LONG_PRESS_SECONDS:
			long_press_fired = true
			_handle_long_press(press_start)
	_refresh_hud()
	_check_victory()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and not match_over:
		_toggle_pause()

# ---------------------------------------------------------------- map

func _build_map() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261129
	for i in range(26):
		var spot := Vector3(rng.randf_range(-66.0, 66.0), 0.0, rng.randf_range(-66.0, 66.0))
		if absf(spot.x) < 16.0 and absf(spot.z) < 16.0:
			continue
		if spot.distance_to(Vector3(-52, 0, -52)) < 20.0 or spot.distance_to(Vector3(52, 0, 52)) < 20.0:
			continue
		var rock := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(rng.randf_range(3.0, 7.0), rng.randf_range(2.0, 4.5), rng.randf_range(3.0, 7.0))
		rock.mesh = box
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.36, 0.33, 0.28)
		rock.material_override = material
		rock.position = spot + Vector3(0, box.size.y * 0.5, 0)
		rock.rotation.y = rng.randf_range(0.0, TAU)
		entities.add_child(rock)
		pathfinder.set_solid_area(spot, maxf(box.size.x, box.size.z) * 0.5 + 0.5, true)
	for supply_position in [Vector3(-36, 0, -30), Vector3(-30, 0, -46), Vector3(36, 0, 30), Vector3(30, 0, 46), Vector3(0, 0, 0), Vector3(-44, 0, 40), Vector3(44, 0, -40)]:
		var supply := SUPPLY_SCENE.instantiate()
		supply.position = supply_position
		entities.add_child(supply)

func _spawn_starting_forces() -> void:
	spawn_building(0, "Command Center", Vector3(-52, 0, -52), true)
	spawn_building(0, "Power Plant", Vector3(-60, 0, -40), true)
	spawn_building(1, "Command Center", Vector3(52, 0, 52), true)
	spawn_building(1, "Power Plant", Vector3(60, 0, 40), true)
	spawn_building(1, "Barracks", Vector3(40, 0, 58), true)
	spawn_building(1, "War Factory", Vector3(58, 0, 24), true)
	for i in range(4):
		spawn_unit(0, "Rifleman", Vector3(-44 + i * 2.5, 0, -44))
	spawn_unit(0, "Main Battle Tank", Vector3(-40, 0, -50))
	spawn_unit(0, "Harvester", Vector3(-44, 0, -38))
	for i in range(4):
		spawn_unit(1, "Rifleman", Vector3(44 - i * 2.5, 0, 44))
	spawn_unit(1, "Main Battle Tank", Vector3(40, 0, 50))
	spawn_unit(1, "Harvester", Vector3(44, 0, 38))
	stats["produced"] = 0
	camera_rig.set_target(Vector3(-48, 0, -46))

# ---------------------------------------------------------------- spawning

func spawn_unit(team: int, type_name: String, world_position: Vector3) -> Node:
	var unit := UNIT_SCENE.instantiate()
	unit.team = team
	unit.configure(type_name)
	unit.position = Vector3(world_position.x, 0.15, world_position.z)
	entities.add_child(unit)
	unit.died.connect(_on_unit_died)
	if team == 0:
		stats["produced"] += 1
	if unit.role == "harvester":
		unit.assign_harvester_targets(get_nearest_supply(world_position), get_nearest_base(team, world_position))
	return unit

func spawn_building(team: int, type_name: String, world_position: Vector3, instant: bool = false) -> Node:
	var building := BUILDING_SCENE.instantiate()
	building.team = team
	building.configure(type_name)
	building.position = Vector3(world_position.x, 0.0, world_position.z)
	entities.add_child(building)
	pathfinder.set_solid_area(world_position, building.footprint_radius, true)
	if not instant:
		building.begin_construction(float(BUILDING_CATALOG.get(type_name, {}).get("time", 8.0)))
		if team == 0:
			stats["built"] += 1
	return building

func building_destroyed(building: Node) -> void:
	pathfinder.set_solid_area(building.global_position, building.footprint_radius, false)
	if building == selected_building:
		selected_building = null
		_build_command_buttons()
	if building.team == 0:
		stats["lost"] += 1
	else:
		stats["destroyed"] += 1

func _on_unit_died(unit: Node) -> void:
	if selected_units.has(unit):
		selected_units.erase(unit)
		_build_command_buttons()
	if unit.team == 0:
		stats["lost"] += 1
	else:
		stats["destroyed"] += 1

# ---------------------------------------------------------------- queries

func find_path(from_world: Vector3, to_world: Vector3) -> PackedVector3Array:
	return pathfinder.find_path(from_world, to_world)

func get_units(team: int, combat_only: bool) -> Array:
	var result: Array = []
	for unit in get_tree().get_nodes_in_group("team_%d_units" % team):
		if is_instance_valid(unit) and not unit.is_dead and (not combat_only or unit.role == "combat"):
			result.append(unit)
	return result

func get_buildings(team: int, type_name: String) -> Array:
	var result: Array = []
	for building in get_tree().get_nodes_in_group("team_%d_buildings" % team):
		if is_instance_valid(building) and not building.is_dead and (type_name == "" or building.building_type == type_name):
			result.append(building)
	return result

func get_nearest_supply(origin: Vector3) -> Node3D:
	var best: Node3D
	var best_distance := INF
	for supply in get_tree().get_nodes_in_group("supplies"):
		if supply.remaining <= 0:
			continue
		var distance := origin.distance_squared_to(supply.global_position)
		if distance < best_distance:
			best_distance = distance
			best = supply
	return best

func get_nearest_base(team: int, origin: Vector3) -> Node3D:
	var best: Node3D
	var best_distance := INF
	for building in get_buildings(team, "Command Center"):
		var distance := origin.distance_squared_to(building.global_position)
		if distance < best_distance:
			best_distance = distance
			best = building
	return best

func get_credits(team: int) -> int:
	return int(credits.get(team, 0))

func add_credits(team: int, amount: int) -> void:
	credits[team] = get_credits(team) + amount
	if team == 0:
		stats["collected"] += amount

func get_power(team: int) -> int:
	var total := 0
	for building in get_buildings(team, ""):
		if building.is_complete():
			total += building.power_delta
	return total

func get_unit_cap(_team: int) -> int:
	match GameState.quality:
		"Low": return 28
		"Medium": return 40
		"High": return 60
		_: return 80

func get_camera_target() -> Vector3:
	return camera_rig.target_position

func set_camera_target(world_position: Vector3) -> void:
	camera_rig.set_target(world_position)

# ---------------------------------------------------------------- production

func queue_unit_from_building(building: Node, type_name: String, cost: int, seconds: float) -> bool:
	if not is_instance_valid(building) or get_credits(building.team) < cost:
		return false
	if get_units(building.team, false).size() >= get_unit_cap(building.team):
		if building.team == 0:
			_notify("Unit cap reached for this quality profile.")
		return false
	var power_penalty := 1.0 if get_power(building.team) >= 0 else 1.8
	if building.queue_unit(type_name, seconds * power_penalty):
		credits[building.team] = get_credits(building.team) - cost
		return true
	return false

func ai_construct(team: int) -> void:
	var base := get_nearest_base(team, Vector3(52, 0, 52))
	if not is_instance_valid(base):
		return
	var wanted := ""
	if get_power(team) < 10:
		wanted = "Power Plant"
	elif get_buildings(team, "War Factory").is_empty():
		wanted = "War Factory"
	elif get_buildings(team, "Defense Tower").size() < 2:
		wanted = "Defense Tower"
	else:
		return
	var cost := int(BUILDING_CATALOG[wanted]["cost"])
	if get_credits(team) < cost:
		return
	for attempt in range(12):
		var angle := randf() * TAU
		var spot := base.global_position + Vector3(cos(angle), 0, sin(angle)) * randf_range(12.0, 22.0)
		if absf(spot.x) < 74.0 and absf(spot.z) < 74.0 and pathfinder.is_area_open(spot, 4.0):
			credits[team] = get_credits(team) - cost
			spawn_building(team, wanted, spot)
			return

# ---------------------------------------------------------------- input

func _unhandled_input(event: InputEvent) -> void:
	if match_over:
		return
	if event is InputEventScreenTouch:
		active_touch_count = maxi(0, active_touch_count + (1 if event.pressed else -1))
		if event.index != 0:
			if press_active:
				_cancel_press()
			return
		if event.pressed:
			_begin_press(event.position)
		else:
			_end_press(event.position)
	elif event is InputEventScreenDrag and event.index == 0 and press_active and active_touch_count == 1:
		_drag_press(event.position)
	elif event is InputEventMouseButton and not DisplayServer.is_touchscreen_available():
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_begin_press(event.position)
			else:
				_end_press(event.position)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			_handle_long_press(event.position)
	elif event is InputEventMouseMotion and press_active and not DisplayServer.is_touchscreen_available():
		_drag_press(event.position)
	elif event.is_action_pressed("pause"):
		_toggle_pause()

func _begin_press(screen_point: Vector2) -> void:
	press_active = true
	press_start = screen_point
	press_time = 0.0
	dragging = false
	long_press_fired = false

func _drag_press(screen_point: Vector2) -> void:
	if long_press_fired or placing_building != "":
		return
	if not dragging and screen_point.distance_to(press_start) > DRAG_THRESHOLD:
		dragging = true
		selection_box.begin(press_start)
	if dragging:
		selection_box.update_end(screen_point)

func _cancel_press() -> void:
	press_active = false
	dragging = false
	selection_box.cancel()

func _end_press(screen_point: Vector2) -> void:
	if not press_active:
		return
	press_active = false
	if long_press_fired:
		return
	if dragging:
		dragging = false
		_select_in_rect(selection_box.finish())
		return
	if placing_building != "":
		_try_place_building(screen_point)
		return
	_handle_tap(screen_point)

func _handle_tap(screen_point: Vector2) -> void:
	var hit := _raycast(screen_point)
	if hit.is_empty():
		return
	var collider: Node = hit.get("collider")
	if collider is RTSUnit:
		if collider.team == 0:
			_select_units([collider])
		elif not selected_units.is_empty():
			_order_attack(collider)
		return
	if collider is RTSBuilding:
		if collider.team == 0:
			_select_building(collider)
		elif not selected_units.is_empty():
			_order_attack(collider)
		return
	if not selected_units.is_empty():
		_order_move(hit["position"])
	else:
		_clear_selection()

func _handle_long_press(screen_point: Vector2) -> void:
	if placing_building != "":
		placing_building = ""
		_notify("Placement cancelled.")
		return
	if selected_units.is_empty():
		return
	var hit := _raycast(screen_point)
	if hit.is_empty():
		return
	_order_attack_move(hit["position"])
	Input.vibrate_handheld(30)

func _raycast(screen_point: Vector2) -> Dictionary:
	var camera := camera_rig.get_camera()
	var from := camera.project_ray_origin(screen_point)
	var to := from + camera.project_ray_normal(screen_point) * 400.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 0b1111
	return get_world_3d().direct_space_state.intersect_ray(query)

# ---------------------------------------------------------------- selection and orders

func _select_units(units: Array) -> void:
	_clear_selection()
	for unit in units:
		unit.set_selected(true)
		selected_units.append(unit)
	_build_command_buttons()

func _select_building(building: Node) -> void:
	_clear_selection()
	selected_building = building
	building.set_selected(true)
	_build_command_buttons()

func _clear_selection() -> void:
	for unit in selected_units:
		if is_instance_valid(unit):
			unit.set_selected(false)
	selected_units.clear()
	if is_instance_valid(selected_building):
		selected_building.set_selected(false)
	selected_building = null
	_build_command_buttons()

func _select_in_rect(rect: Rect2) -> void:
	var camera := camera_rig.get_camera()
	var found: Array = []
	for unit in get_units(0, false):
		if camera.is_position_behind(unit.global_position):
			continue
		if rect.has_point(camera.unproject_position(unit.global_position)):
			found.append(unit)
	if not found.is_empty():
		_select_units(found)

func _order_move(target: Vector3) -> void:
	var count := selected_units.size()
	var columns := maxi(1, ceili(sqrt(float(count))))
	var index := 0
	for unit in selected_units:
		if not is_instance_valid(unit):
			continue
		var offset := Vector3((index % columns) * 2.4 - columns * 1.2, 0, floori(index / float(columns)) * 2.4)
		unit.set_move_target(target + offset)
		index += 1

func _order_attack(target: Node3D) -> void:
	for unit in selected_units:
		if is_instance_valid(unit):
			unit.issue_attack(target)

func _order_attack_move(target: Vector3) -> void:
	var enemies := get_units(1, false) + get_buildings(1, "")
	for unit in selected_units:
		if not is_instance_valid(unit) or unit.role != "combat":
			continue
		var nearest: Node3D
		var nearest_distance := INF
		for enemy in enemies:
			var distance := target.distance_squared_to(enemy.global_position)
			if distance < nearest_distance and distance < 30.0 * 30.0:
				nearest_distance = distance
				nearest = enemy
		if is_instance_valid(nearest):
			unit.issue_attack(nearest)
		else:
			unit.set_move_target(target)
	_notify("Attack-move ordered.")

# ---------------------------------------------------------------- building placement

func _start_placement(type_name: String) -> void:
	var cost := int(BUILDING_CATALOG[type_name]["cost"])
	if get_credits(0) < cost:
		_notify("Not enough credits for %s (%d)." % [type_name, cost])
		return
	placing_building = type_name
	_notify("Tap the ground near your base to place %s. Long-press to cancel." % type_name)

func _try_place_building(screen_point: Vector2) -> void:
	var hit := _raycast(screen_point)
	if hit.is_empty():
		return
	var spot: Vector3 = hit["position"]
	var base := get_nearest_base(0, spot)
	if not is_instance_valid(base) or base.global_position.distance_to(spot) > 34.0:
		_notify("Too far from your Command Center.")
		return
	if not pathfinder.is_area_open(spot, 4.0):
		_notify("Terrain blocked. Choose another spot.")
		return
	var cost := int(BUILDING_CATALOG[placing_building]["cost"])
	if get_credits(0) < cost:
		_notify("Not enough credits.")
		placing_building = ""
		return
	credits[0] = get_credits(0) - cost
	spawn_building(0, placing_building, spot)
	_notify("%s under construction." % placing_building)
	placing_building = ""

# ---------------------------------------------------------------- HUD

func _build_command_buttons() -> void:
	for child in production_panel.get_children():
		child.queue_free()
	for child in build_panel.get_children():
		child.queue_free()
	if is_instance_valid(selected_building) and selected_building.is_complete():
		for unit_name in UNIT_CATALOG.keys():
			var info: Dictionary = UNIT_CATALOG[unit_name]
			if info["from"] != selected_building.building_type:
				continue
			var button := Button.new()
			button.text = "%s  $%d" % [unit_name, info["cost"]]
			button.custom_minimum_size = Vector2(0, 46)
			button.pressed.connect(func() -> void:
				if not queue_unit_from_building(selected_building, unit_name, int(info["cost"]), float(info["time"])):
					_notify("Cannot queue %s." % unit_name)
			)
			production_panel.add_child(button)
	for building_name in BUILDING_CATALOG.keys():
		var info: Dictionary = BUILDING_CATALOG[building_name]
		var button := Button.new()
		button.text = "Build %s  $%d" % [building_name, info["cost"]]
		button.custom_minimum_size = Vector2(0, 46)
		button.pressed.connect(func() -> void: _start_placement(building_name))
		build_panel.add_child(button)
	if not selected_units.is_empty():
		var stop_button := Button.new()
		stop_button.text = "STOP"
		stop_button.custom_minimum_size = Vector2(0, 46)
		stop_button.pressed.connect(func() -> void:
			for unit in selected_units:
				if is_instance_valid(unit):
					unit.stop()
		)
		production_panel.add_child(stop_button)

func _refresh_hud() -> void:
	credits_label.text = "CREDITS  %d" % get_credits(0)
	var power := get_power(0)
	power_label.text = "POWER  %+d" % power
	power_label.modulate = Color("8ff0a0") if power >= 0 else Color("ff7b6b")
	timer_label.text = "%02d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]
	if not selected_units.is_empty():
		var counts := {}
		for unit in selected_units:
			if is_instance_valid(unit):
				counts[unit.unit_type] = int(counts.get(unit.unit_type, 0)) + 1
		var parts: Array = []
		for key in counts.keys():
			parts.append("%dx %s" % [counts[key], key])
		selection_label.text = ", ".join(parts)
	elif is_instance_valid(selected_building):
		var queue_text := ""
		for item in selected_building.production_queue:
			queue_text += "\n- %s (%.0fs)" % [item["unit_type"], item["remaining"]]
		selection_label.text = "%s  %d/%d%s" % [selected_building.building_type, ceili(selected_building.health), ceili(selected_building.max_health), queue_text]
	else:
		selection_label.text = "Tap a unit or building. Drag to box-select. Long-press ground for attack-move."

func _notify(message: String) -> void:
	notification_label.text = message
	notification_label.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(3.5)
	tween.tween_property(notification_label, "modulate:a", 0.0, 0.8)

func _toggle_pause() -> void:
	get_tree().paused = not get_tree().paused
	pause_panel.visible = get_tree().paused

func _on_pause_pressed() -> void:
	_toggle_pause()

func _on_resume_pressed() -> void:
	_toggle_pause()

func _on_quit_pressed() -> void:
	GameState.return_to_menu()

func _on_rotate_left_pressed() -> void:
	camera_rig.rotate_camera(PI / 8.0)

func _on_rotate_right_pressed() -> void:
	camera_rig.rotate_camera(-PI / 8.0)

func _on_select_all_pressed() -> void:
	_select_units(get_units(0, true))

# ---------------------------------------------------------------- victory

func _check_victory() -> void:
	var player_base := get_buildings(0, "Command Center")
	var enemy_base := get_buildings(1, "Command Center")
	if enemy_base.is_empty():
		_finish_match(true)
	elif player_base.is_empty():
		_finish_match(false)

func _finish_match(victory: bool) -> void:
	match_over = true
	result_panel.visible = true
	result_label.text = "%s\n\nTime %02d:%02d\nUnits produced %d\nEnemy destroyed %d\nLosses %d\nStructures built %d\nSupply collected %d" % [
		"MISSION ACCOMPLISHED" if victory else "MISSION FAILED",
		int(elapsed) / 60, int(elapsed) % 60,
		stats["produced"], stats["destroyed"], stats["lost"], stats["built"], stats["collected"]
	]
	GameState.record_result(victory, stats, elapsed)
