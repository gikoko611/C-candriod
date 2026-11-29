extends CharacterBody3D
class_name RTSUnit

signal died(unit)
signal health_changed(unit, current_health, maximum_health)

@export var team := 0
@export var unit_type := "Rifleman"
@export var max_health := 100.0
@export var move_speed := 6.0
@export var weapon_damage := 12.0
@export var attack_range := 8.0
@export var reload_time := 0.8
@export var role := "combat"

var health := 100.0
var selected := false
var current_state := "idle"
var attack_target: Node3D
var move_path := PackedVector3Array()
var path_index := 0
var reload_remaining := 0.0
var repath_remaining := 0.0
var cargo := 0
var cargo_capacity := 100
var supply_target: Node3D
var home_base: Node3D
var harvest_delay := 0.0
var is_dead := false

@onready var hull: MeshInstance3D = $Hull
@onready var turret: Node3D = $Turret
@onready var selection_ring: MeshInstance3D = $SelectionRing
@onready var health_fill: MeshInstance3D = $HealthBar/Fill
@onready var state_label: Label3D = $StateLabel

func _ready() -> void:
	health = max_health
	add_to_group("units")
	add_to_group("team_%d_units" % team)
	_apply_visual_identity()
	set_selected(false)

func configure(type_name: String) -> void:
	unit_type = type_name
	match unit_type:
		"Rifleman":
			max_health = 100.0
			move_speed = 6.2
			weapon_damage = 12.0
			attack_range = 8.0
			reload_time = 0.75
			role = "combat"
			scale = Vector3(0.55, 0.75, 0.55)
		"Missile Soldier":
			max_health = 120.0
			move_speed = 5.4
			weapon_damage = 28.0
			attack_range = 12.0
			reload_time = 1.8
			role = "combat"
			scale = Vector3(0.6, 0.8, 0.6)
		"Main Battle Tank":
			max_health = 440.0
			move_speed = 4.5
			weapon_damage = 48.0
			attack_range = 12.0
			reload_time = 1.7
			role = "combat"
			scale = Vector3(1.35, 0.85, 1.75)
		"Harvester":
			max_health = 280.0
			move_speed = 4.0
			weapon_damage = 0.0
			attack_range = 0.0
			reload_time = 1.0
			role = "harvester"
			scale = Vector3(1.2, 0.9, 1.5)
	health = max_health

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	reload_remaining = maxf(0.0, reload_remaining - delta)
	repath_remaining = maxf(0.0, repath_remaining - delta)
	if role == "harvester":
		_update_harvester(delta)
	elif is_instance_valid(attack_target):
		_update_combat()
	elif current_state == "attacking":
		attack_target = null
		current_state = "idle"
	_update_movement()
	_update_state_label()

func set_selected(value: bool) -> void:
	selected = value
	if is_instance_valid(selection_ring):
		selection_ring.visible = selected

func set_move_target(target_position: Vector3) -> void:
	attack_target = null
	current_state = "moving"
	var battlefield := get_tree().get_first_node_in_group("battlefield")
	if is_instance_valid(battlefield) and battlefield.has_method("find_path"):
		move_path = battlefield.find_path(global_position, target_position)
	else:
		move_path = PackedVector3Array([target_position])
	path_index = 0

func issue_attack(target: Node3D) -> void:
	if role != "combat" or not is_instance_valid(target) or target == self:
		return
	attack_target = target
	current_state = "attacking"
	repath_remaining = 0.0

func stop() -> void:
	velocity = Vector3.ZERO
	move_path.clear()
	path_index = 0
	attack_target = null
	current_state = "idle"

func assign_harvester_targets(supply: Node3D, base: Node3D) -> void:
	supply_target = supply
	home_base = base
	current_state = "seeking_supply"
	if is_instance_valid(supply_target):
		set_move_target(supply_target.global_position)
		current_state = "seeking_supply"

func take_damage(amount: float, source: Node = null) -> void:
	if is_dead:
		return
	health = maxf(0.0, health - amount)
	health_changed.emit(self, health, max_health)
	_update_health_bar()
	if health <= 0.0:
		_die()
	elif role == "combat" and source is Node3D and not is_instance_valid(attack_target):
		issue_attack(source)

func _update_combat() -> void:
	if not is_instance_valid(attack_target) or not attack_target.has_method("take_damage"):
		attack_target = null
		current_state = "idle"
		return
	var flat_target := Vector3(attack_target.global_position.x, global_position.y, attack_target.global_position.z)
	var distance := global_position.distance_to(flat_target)
	if distance <= attack_range:
		move_path.clear()
		velocity = Vector3.ZERO
		look_at(flat_target, Vector3.UP, true)
		if is_instance_valid(turret):
			turret.look_at(flat_target, Vector3.UP, true)
		if reload_remaining <= 0.0:
			attack_target.take_damage(weapon_damage, self)
			reload_remaining = reload_time
	else:
		if repath_remaining <= 0.0:
			var battlefield := get_tree().get_first_node_in_group("battlefield")
			if is_instance_valid(battlefield):
				move_path = battlefield.find_path(global_position, flat_target)
				path_index = 0
			repath_remaining = 0.75

func _update_movement() -> void:
	if path_index >= move_path.size():
		velocity = Vector3.ZERO
		if current_state == "moving":
			current_state = "idle"
		move_and_slide()
		return
	var waypoint: Vector3 = move_path[path_index]
	waypoint.y = global_position.y
	var offset := waypoint - global_position
	if offset.length() < 0.55:
		path_index += 1
		return
	var direction := offset.normalized()
	velocity = direction * move_speed
	var desired_angle := atan2(direction.x, direction.z)
	rotation.y = lerp_angle(rotation.y, desired_angle, 0.16)
	move_and_slide()

func _update_harvester(delta: float) -> void:
	if not is_instance_valid(supply_target) or not is_instance_valid(home_base):
		var battlefield := get_tree().get_first_node_in_group("battlefield")
		if is_instance_valid(battlefield):
			supply_target = battlefield.get_nearest_supply(global_position)
			home_base = battlefield.get_nearest_base(team, global_position)
		if not is_instance_valid(supply_target) or not is_instance_valid(home_base):
			return
	if cargo <= 0:
		if current_state != "seeking_supply" and current_state != "harvesting":
			set_move_target(supply_target.global_position)
			current_state = "seeking_supply"
		if global_position.distance_to(supply_target.global_position) < 3.0:
			move_path.clear()
			current_state = "harvesting"
			harvest_delay += delta
			if harvest_delay >= 1.5:
				harvest_delay = 0.0
				cargo = int(supply_target.extract(cargo_capacity))
				if cargo > 0:
					set_move_target(home_base.global_position)
					current_state = "returning_supply"
				else:
					supply_target = null
	else:
		if global_position.distance_to(home_base.global_position) < 4.0:
			move_path.clear()
			var battlefield := get_tree().get_first_node_in_group("battlefield")
			if is_instance_valid(battlefield):
				battlefield.add_credits(team, cargo)
			cargo = 0
			set_move_target(supply_target.global_position)
			current_state = "seeking_supply"

func _apply_visual_identity() -> void:
	var material := StandardMaterial3D.new()
	material.roughness = 0.78
	if role == "harvester":
		material.albedo_color = Color("d0a641") if team == 0 else Color("9e6b32")
	elif team == 0:
		material.albedo_color = Color("4e7790")
	else:
		material.albedo_color = Color("a34842")
	hull.material_override = material
	var turret_mesh := turret.get_node_or_null("Mesh") as MeshInstance3D
	if is_instance_valid(turret_mesh):
		turret_mesh.material_override = material

func _update_health_bar() -> void:
	if is_instance_valid(health_fill):
		health_fill.scale.x = maxf(0.01, health / max_health)

func _update_state_label() -> void:
	if not is_instance_valid(state_label):
		return
	state_label.text = "%s  %d/%d" % [unit_type, ceili(health), ceili(max_health)]
	state_label.visible = selected

func _die() -> void:
	is_dead = true
	collision_layer = 0
	collision_mask = 0
	velocity = Vector3.ZERO
	move_path.clear()
	died.emit(self)
	var tween := create_tween()
	tween.tween_property(self, "rotation:z", PI * 0.5, 0.35)
	tween.parallel().tween_property(self, "scale", scale * 0.25, 0.6)
	tween.tween_interval(0.45)
	tween.tween_callback(queue_free)
