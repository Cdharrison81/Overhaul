#Written by Cason Harrison 2026 
extends Control

@onready var summary: Label = $Center/Column/Summary
@onready var play_again: Button = $Center/Column/PlayAgainButton
@onready var menu_button: Button = $Center/Column/MenuButton
@onready var quit_button: Button = $Center/Column/QuitButton

func _ready() -> void:
	AudioManager.stop_all()
	var t := int(GameManager.play_time)
	summary.text = "Time %d:%02d     Pushes %d" % [int(t / 60.0), t % 60, GameManager.pushes]
	play_again.pressed.connect(_on_play_again)
	menu_button.pressed.connect(_on_menu)
	quit_button.pressed.connect(_on_quit)
	play_again.grab_focus()

func _on_play_again() -> void:
	GameManager.reset_run()
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_quit() -> void:
	get_tree().quit()
