extends StaticBody3D
class_name RTSBuilding

signal died(building)
signal production_changed(building)

@export var team: int = 0
@export var building_type: String = "Command Center"
@export var max_health: float = 1200.0
@export var power_delta: int = 0
@export var footprint_radius: float = 4.0
@export var weapon_damage: float = 0.0
@export var attack_range: float = 0.0
@export var reload_time: float = 1.0

var health: float = 1200.0
var selected: bool = false
var construction_progress: float = 1.0
var construction_duration: float = 0.0
var production_queue: Array[Dictionary] = []
var is_dead: bool = false
var reload_remaining: float = 0.0
var scan_remaining: float = 0.0
var current_target: RTSUnit

@onready var mesh: MeshInstance3D = $Mesh
@onready var selection_base: MeshInstance3D = $SelectionBase
@onready var health_fill: MeshInstance3D = $HealthBar/Fill
@onready var label: Label3D = $Label
@onready var spawn_point: Marker3D = $SpawnPoint

func _ready() -> void:
	health = max_health
	add_to_group("buildings")
	add_to_group("team_%d_buildings" % team)
	_apply_visual_identity()
	set_selected(false)
	_update_label()

func configure(type_name: String) -> void:
	building_type = type_name
	match building_type:
		"Command Center":
			max_health = 1600.0
			power_delta = 20
			footprint_radius = 5.0
			scale = Vector3(1.35, 1.2, 1.35)
		"Power Plant":
			max_health = 700.0
			power_delta = 60
			footprint_radius = 3.5
			scale = Vector3(0.9, 1.25, 0.9)
		"Barracks":
			max_health = 800.0
			power_delta = -10
			footprint_radius = 3.5
			scale = Vector3(1.05, 0.75, 1.05)
		"War Factory":
			max_health = 1200.0
			power_delta = -20
			footprint_radius = 5.0
			scale = Vector3(1.45, 0.8, 1.2)
		"Defense Tower":
			max_health = 900.0
			power_delta = -15
			footprint_radius = 2.5
			scale = Vector3(0.65, 1.6, 0.65)
			weapon_damage = 30.0
			attack_range = 16.0
			reload_time = 1.1
	health = max_health

func _process(delta: float) -> void:
	if is_dead:
		return
	if construction_progress < 1.0:
		construction_progress = minf(1.0, construction_progress + delta / maxf(construction_duration, 0.1))
		mesh.scale.y = maxf(0.08, construction_progress)
		_update_label()
		return
	if weapon_damage > 0.0:
		_update_defense(delta)
	if production_queue.is_empty():
		return
	production_queue[0]["remaining"] = float(production_queue[0]["remaining"]) - delta
	if float(production_queue[0]["remaining"]) <= 0.0:
		var item: Dictionary = production_queue.pop_front()
		var battlefield: Node = get_tree().get_first_node_in_group("battlefield")
		if is_instance_valid(battlefield):
			battlefield.spawn_unit(team, str(item["unit_type"]), spawn_point.global_position)
		production_changed.emit(self)
		_update_label()

func _update_defense(delta: float) -> void:
	reload_remaining = maxf(0.0, reload_remaining - delta)
	scan_remaining = maxf(0.0, scan_remaining - delta)
	var battlefield: Node = get_tree().get_first_node_in_group("battlefield")
	if not is_instance_valid(battlefield):
		return
	var power_ok: bool = battlefield.get_power(team) >= 0
	if not power_ok:
		return
	if is_instance_valid(current_target) and not current_target.is_dead and global_position.distance_to(current_target.global_position) <= attack_range:
		if reload_remaining <= 0.0:
			current_target.take_damage(weapon_damage, self)
			reload_remaining = reload_time
		return
	current_target = null
	if scan_remaining > 0.0:
		return
	scan_remaining = 0.5
	var enemy_team: int = 1 if team == 0 else 0
	var best_distance: float = attack_range * attack_range
	for unit_value in battlefield.get_units(enemy_team, false):
		var unit: RTSUnit = unit_value as RTSUnit
		if not is_instance_valid(unit):
			continue
		var distance: float = global_position.distance_squared_to(unit.global_position)
		if distance <= best_distance:
			best_distance = distance
			current_target = unit

func begin_construction(duration: float) -> void:
	construction_duration = duration
	construction_progress = 0.01
	mesh.scale.y = 0.08

func is_complete() -> bool:
	return construction_progress >= 1.0

func queue_unit(type_name: String, seconds: float) -> bool:
	if not is_complete() or production_queue.size() >= 5:
		return false
	production_queue.append({"unit_type": type_name, "remaining": seconds, "total": seconds})
	production_changed.emit(self)
	_update_label()
	return true

func set_selected(value: bool) -> void:
	selected = value
	if is_instance_valid(selection_base):
		selection_base.visible = selected
	_update_label()

func take_damage(amount: float, _source: Node = null) -> void:
	if is_dead:
		return
	health = maxf(0.0, health - amount)
	if is_instance_valid(health_fill):
		health_fill.scale.x = maxf(0.01, health / max_health)
	_update_label()
	if health <= 0.0:
		_die()

func _apply_visual_identity() -> void:
	var material := StandardMaterial3D.new()
	material.roughness = 0.85
	material.albedo_color = Color("365d70") if team == 0 else Color("793936")
	mesh.material_override = material

func _update_label() -> void:
	if not is_instance_valid(label):
		return
	var status := "%s\n%d/%d" % [building_type, ceili(health), ceili(max_health)]
	if construction_progress < 1.0:
		status += "\nCONSTRUCTING %d%%" % floori(construction_progress * 100.0)
	elif not production_queue.is_empty():
		status += "\n%s %.1fs" % [production_queue[0]["unit_type"], production_queue[0]["remaining"]]
	label.text = status
	label.visible = selected or construction_progress < 1.0

func _die() -> void:
	is_dead = true
	collision_layer = 0
	collision_mask = 0
	died.emit(self)
	var battlefield: Node = get_tree().get_first_node_in_group("battlefield")
	if is_instance_valid(battlefield) and battlefield.has_method("building_destroyed"):
		battlefield.building_destroyed(self)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector3(scale.x * 1.15, 0.05, scale.z * 1.15), 0.65)
	tween.tween_callback(queue_free)
