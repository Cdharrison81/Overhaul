#Written by Cason Harrison 2026
extends Control

@onready var start_button: Button = $Center/Column/StartButton
@onready var how_button: Button = $Center/Column/HowToPlayButton
@onready var settings_button: Button = $Center/Column/SettingsButton
@onready var quit_button: Button = $Center/Column/QuitButton

func _ready() -> void:
	start_button.pressed.connect(_on_start)
	how_button.pressed.connect(_on_how_to_play)
	settings_button.pressed.connect(_on_settings)
	quit_button.pressed.connect(_on_quit)
	start_button.grab_focus()

func _on_start() -> void:
	GameManager.reset_run()
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	

func _on_how_to_play() -> void:
	get_tree().change_scene_to_file("res://scenes/how_to_play.tscn")

func _on_settings() -> void:
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _on_quit() -> void:
	get_tree().quit()
