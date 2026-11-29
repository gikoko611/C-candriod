extends Node
class_name RTSAIController

@export var team: int = 1
@export var difficulty: String = "Normal"

var battlefield: Node
var think_timer: float = 0.0
var build_timer: float = 8.0

func setup(owner_battlefield: Node, ai_team: int, level: String) -> void:
	battlefield = owner_battlefield
	team = ai_team
	difficulty = level

func _process(delta: float) -> void:
	if not is_instance_valid(battlefield):
		return
	think_timer -= delta
	build_timer -= delta
	if think_timer <= 0.0:
		think_timer = _think_interval()
		_run_strategy()

func _run_strategy() -> void:
	_train_counter_units()
	_assign_combat_targets()
	if build_timer <= 0.0:
		build_timer = 18.0
		battlefield.ai_construct(team)

func _train_counter_units() -> void:
	var factories: Array = battlefield.get_buildings(team, "War Factory")
	var barracks: Array = battlefield.get_buildings(team, "Barracks")
	var enemy_count: int = battlefield.get_units(0, true).size()
	var own_count: int = battlefield.get_units(team, true).size()
	if own_count >= battlefield.get_unit_cap(team):
		return
	if not factories.is_empty() and battlefield.get_credits(team) >= 600 and (enemy_count >= own_count or difficulty in ["Hard", "Brutal", "Insane"]):
		battlefield.queue_unit_from_building(factories[0], "Main Battle Tank", 600, _production_multiplier() * 8.0)
	elif not barracks.is_empty() and battlefield.get_credits(team) >= 180:
		battlefield.queue_unit_from_building(barracks[0], "Missile Soldier", 180, _production_multiplier() * 4.0)

func _assign_combat_targets() -> void:
	var enemies: Array = battlefield.get_units(0, false)
	if enemies.is_empty():
		enemies = battlefield.get_buildings(0, "")
	if enemies.is_empty():
		return
	for unit in battlefield.get_units(team, true):
		if unit.current_state == "idle" or not is_instance_valid(unit.attack_target):
			var target: Node3D = _nearest_target(unit.global_position, enemies)
			if is_instance_valid(target):
				unit.issue_attack(target)

func _nearest_target(origin: Vector3, targets: Array) -> Node3D:
	var best: Node3D
	var best_distance: float = INF
	for target_value in targets:
		var target: Node3D = target_value as Node3D
		if not is_instance_valid(target):
			continue
		var distance: float = origin.distance_squared_to(target.global_position)
		if distance < best_distance:
			best_distance = distance
			best = target
	return best

func _think_interval() -> float:
	match difficulty:
		"Easy": return 5.5
		"Hard": return 2.4
		"Brutal": return 1.6
		"Insane": return 1.0
		_: return 3.5

func _production_multiplier() -> float:
	match difficulty:
		"Easy": return 1.35
		"Hard": return 0.88
		"Brutal": return 0.72
		"Insane": return 0.58
		_: return 1.0
