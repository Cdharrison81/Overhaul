#Written by Cason Harrison 2026
extends Control

@onready var back_button: Button = $Margin/Column/BackButton

func _ready() -> void:
	back_button.pressed.connect(_on_back)
	back_button.grab_focus()

func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
