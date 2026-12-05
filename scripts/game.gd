#Written by Cason Harrison 2026
extends Node3D

@onready var rooms_holder: Node3D = $Rooms
@onready var david: Player = $David
@onready var objective_label: Label = $HUD/Objective
@onready var room_label: Label = $HUD/RoomLabel
@onready var prompt_label: Label = $HUD/Prompt
@onready var message_label: Label = $HUD/Message

var terminal: TerminalUI
var room: Room
var _msg_id := 0

func _ready() -> void:
	GameManager.state_changed.connect(_update_hud)
	GameManager.message.connect(_show_message)
	GameManager.timing = true
	$PauseMenu.restart_requested.connect(_restart_room)
	terminal = TerminalUI.new()
	add_child(terminal)
	load_room(0)
	AudioManager.start_ambience()

func _restart_room() -> void:
	GameManager.reset_room(GameManager.current_room)
	load_room(GameManager.current_room)

func load_room(i: int) -> void:
	GameManager.current_room = i
	if room != null:
		room.queue_free()
	room = Room.new()
	rooms_holder.add_child(room)
	room.setup(i)
	room.repair_requested.connect(_on_repair)
	room.terminal_requested.connect(_on_terminal)
	room.exit_reached.connect(_on_exit)
	david.global_position = room.to_global(room.cell_to_local(room.david_cell)) + Vector3(0, 0.6, 0)
	_update_hud()

func _show_message(text: String) -> void:
	_msg_id += 1
	var my_id := _msg_id
	message_label.text = text
	await get_tree().create_timer(3.0).timeout
	if my_id == _msg_id:
		message_label.text = ""

func _on_terminal(_i: int) -> void:
	terminal.open(GameManager.current_room)
	

func _on_repair(i: int) -> void:
	if GameManager.repaired[i]:
		AudioManager.play("error")
		GameManager.message.emit("Already repaired")
	elif not GameManager.plate_done[i]:
		AudioManager.play("error")
		GameManager.message.emit("Junction unpowered: activate all pressure plates first")
	elif not GameManager.nanite_found[i]:
		AudioManager.play("error")
		GameManager.message.emit("Repair needs a Reconstructive Nanite")
	else:
		AudioManager.play("repair_complete")
		GameManager.repaired[i] = true
		GameManager.state_changed.emit()
		room.refresh_visuals()
		if room.door != null:
			GameManager.message.emit("Power restored - the door is open")
		else:
			_finish_game()

func _finish_game() -> void:
	AudioManager.play("reactor_start")
	GameManager.timing = false
	david.set_physics_process(false)
	david.set_process_unhandled_input(false)
	GameManager.message.emit("Reactor online!")
	await get_tree().create_timer(3.0).timeout
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/win.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reset_puzzle") and room != null:
		var did := false
		for k in room.crates:
			if not k.docked:
				k.reset_to_start()
				did = true
		if did:
			GameManager.message.emit("Crates reset")

func _on_exit(i: int) -> void:
	if not GameManager.door_open(i):
		return
	if i >= RoomData.GRIDS.size() - 1:
		return
	load_room.call_deferred(i + 1)

func _update_hud() -> void:
	var i := GameManager.current_room
	room_label.text = "Sector %d - %s" % [i + 1, RoomData.ROOM_NAMES[i]]
	objective_label.text = GameManager.objective_text(i)

func _process(_delta: float) -> void:
	var it := david.nearest_interactable()
	if it != null:
		prompt_label.text = "Press E: " + it.prompt
	else:
		prompt_label.text = ""
