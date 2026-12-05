#Written by Cason Harrison 2026
extends CanvasLayer

signal restart_requested

@onready var resume_button: Button = $Center/Column/ResumeButton
@onready var restart_button: Button = $Center/Column/RestartButton
@onready var menu_button: Button = $Center/Column/MenuButton
@onready var quit_button: Button = $Center/Column/QuitButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # without this the menu freezes along with the game
	visible = false
	resume_button.pressed.connect(_resume)
	restart_button.pressed.connect(_on_restart)
	menu_button.pressed.connect(_on_menu)
	quit_button.pressed.connect(_on_quit)

func _unhandled_input(event: InputEvent) -> void:
	for t in get_tree().get_nodes_in_group("terminal_ui"):
		if t.visible:
			return
	if not event.is_action_pressed("pause"):
		return
	if not GameManager.timing:
		return
	if visible:
		_resume()
	else:
		_open()
	get_viewport().set_input_as_handled()

func _open() -> void:
	visible = true
	get_tree().paused = true
	resume_button.grab_focus()

func _resume() -> void:
	visible = false
	get_tree().paused = false

func _on_restart() -> void:
	_resume()
	restart_requested.emit()

func _on_menu() -> void:
	AudioManager.stop_all()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_quit() -> void:
	get_tree().quit()
