#Written by Cason Harrison 2026
extends Control

@onready var vol_slider: HSlider = $Center/Column/VolumeRow/VolSlider
@onready var fullscreen_check: CheckBox = $Center/Column/FullscreenCheck
@onready var back_button: Button = $Center/Column/BackButton

func _ready() -> void:
	vol_slider.value = GameManager.master_volume
	fullscreen_check.button_pressed = GameManager.fullscreen
	vol_slider.value_changed.connect(_on_volume_changed)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	back_button.pressed.connect(_on_back)
	back_button.grab_focus()

func _on_volume_changed(value: float) -> void:
	GameManager.master_volume = value
	GameManager.apply_settings()

func _on_fullscreen_toggled(on: bool) -> void:
	GameManager.fullscreen = on
	GameManager.apply_settings()

func _on_back() -> void:
	GameManager.save_settings()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
