extends Node

const SETTINGS_PATH := "user://settings.cfg"
const PROFILE_PATH := "user://profile.cfg"

var game_mode: String = "skirmish"
var player_faction: String = "Western Alliance"
var enemy_faction: String = "Eastern Empire"
var difficulty: String = "Normal"
var quality: String = "Low"
var master_volume: float = 0.8
var effects_volume: float = 0.9
var profile := {"wins": 0, "losses": 0, "matches": 0, "enemies_destroyed": 0, "resources_collected": 0, "play_seconds": 0.0}

func _ready() -> void:
	load_settings()
	load_profile()
	apply_settings()

func start_match(mode: String, selected_difficulty: String = "Normal") -> void:
	game_mode = mode
	difficulty = selected_difficulty
	get_tree().change_scene_to_file("res://scenes/battlefield.tscn")

func return_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func set_quality(value: String) -> void:
	quality = value
	apply_settings()
	save_settings()

func apply_settings() -> void:
	match quality:
		"Low":
			Engine.max_fps = 30
			get_viewport().scaling_3d_scale = 0.75
		"Medium":
			Engine.max_fps = 45
			get_viewport().scaling_3d_scale = 0.85
		"High":
			Engine.max_fps = 60
			get_viewport().scaling_3d_scale = 1.0
		"Ultra":
			Engine.max_fps = 60
			get_viewport().scaling_3d_scale = 1.0
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(maxf(master_volume, 0.001)))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Effects"), linear_to_db(maxf(effects_volume, 0.001)))

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("graphics", "quality", quality)
	config.set_value("audio", "master", master_volume)
	config.set_value("audio", "effects", effects_volume)
	config.save(SETTINGS_PATH)

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	quality = str(config.get_value("graphics", "quality", "Low"))
	master_volume = float(config.get_value("audio", "master", 0.8))
	effects_volume = float(config.get_value("audio", "effects", 0.9))

func record_result(victory: bool, match_stats: Dictionary, seconds: float) -> void:
	profile["matches"] = int(profile["matches"]) + 1
	profile["wins" if victory else "losses"] = int(profile["wins" if victory else "losses"]) + 1
	profile["enemies_destroyed"] = int(profile["enemies_destroyed"]) + int(match_stats.get("destroyed", 0))
	profile["resources_collected"] = int(profile["resources_collected"]) + int(match_stats.get("collected", 0))
	profile["play_seconds"] = float(profile["play_seconds"]) + seconds
	save_profile()

func save_profile() -> void:
	var config := ConfigFile.new()
	for key in profile.keys():
		config.set_value("profile", key, profile[key])
	config.save(PROFILE_PATH)

func load_profile() -> void:
	var config := ConfigFile.new()
	if config.load(PROFILE_PATH) != OK:
		return
	for key in profile.keys():
		profile[key] = config.get_value("profile", key, profile[key])

func get_profile_summary() -> String:
	var total_seconds := int(float(profile["play_seconds"]))
	return "Matches: %d\nVictories: %d\nDefeats: %d\nEnemy units/structures destroyed: %d\nSupply collected: %d\nBattle time: %dh %02dm" % [
		int(profile["matches"]), int(profile["wins"]), int(profile["losses"]), int(profile["enemies_destroyed"]), int(profile["resources_collected"]), total_seconds / 3600, (total_seconds / 60) % 60
	]
