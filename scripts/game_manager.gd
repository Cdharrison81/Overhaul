#Written by Cason Harrison 2026
extends Node

var master_volume: float = 0.8
var fullscreen: bool = false
signal message(text: String)
signal state_changed

var nanite_found := [false, false, false]
var plate_done := [false, false, false]
var repaired := [false, false, false]
var log_unlocked: Array = [false, false, false]
var play_time := 0.0
var pushes := 0
var timing := false

func reset_run() -> void:
	for i in 3:
		nanite_found[i] = false
		plate_done[i] = false
		repaired[i] = false
		play_time = 0.0
		pushes = 0
		timing = false
		current_room = 0
		log_unlocked = [false, false, false]

func _process(delta: float) -> void:
	if timing:
		play_time += delta

func reset_room(i: int) -> void:
	plate_done[i] = false
	nanite_found[i] = false
	repaired[i] = false

const SETTINGS_PATH := "user://settings.cfg"

func _ready() -> void:
	load_settings()

func apply_settings() -> void:
	if master_volume <= 0.001:
		AudioServer.set_bus_volume_db(0, -80.0)
	else:
		AudioServer.set_bus_volume_db(0, linear_to_db(master_volume))
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "master_volume", master_volume)
	cfg.set_value("settings", "fullscreen", fullscreen)
	cfg.save(SETTINGS_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		master_volume = cfg.get_value("settings", "master_volume", 0.8)
		fullscreen = cfg.get_value("settings", "fullscreen", false)
	apply_settings()
var current_room := 0

func door_open(i: int) -> bool:
	return plate_done[i] and repaired[i]
	
func objective_text(i: int) -> String:
	var last: bool = i == RoomData.GRIDS.size() - 1
	if repaired[i]:
		if last:
			return "Reactor starting..."
		return "Sector repaired - head through the open door"
	if not plate_done[i] and not nanite_found[i]:
		return "Push crates onto the pressure plates and find a Reconstructive Nanite"
	if not plate_done[i]:
		return "Push crates onto the pressure plates"
	if not nanite_found[i]:
		return "Find a Reconstructive Nanite"
	if last:
		return "Repair the Reactor Core (E / Left Click)"
	return "Repair the node (E / Left Click)"
