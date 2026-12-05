
extends Node

const SOUNDS := ["ui_click", "pickup", "crate_push", "crate_dock", "repair_complete",
	"door_open", "error", "terminal_access", "reactor_start"]

var _streams := {}
var _pool: Array[AudioStreamPlayer] = []
var _ambience := AudioStreamPlayer.new()
var _hover := AudioStreamPlayer.new()
var _hover_on := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # so click sounds still play while paused
	for n in SOUNDS:
		_streams[n] = load("res://audio/%s.wav" % n)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	add_child(_ambience)
	_ambience.stream = load("res://audio/station_ambience.ogg")
	_ambience.volume_db = -12.0
	_ambience.finished.connect(func(): _ambience.play())
	add_child(_hover)
	_hover.stream = load("res://audio/hover_loop.wav")
	_hover.finished.connect(func(): if _hover_on: _hover.play())
	get_tree().node_added.connect(_on_node_added)

func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		node.pressed.connect(func(): play("ui_click"))   # every button in the game clicks

func play(sound: String) -> void:
	if not _streams.has(sound):
		return
	for p in _pool:
		if not p.playing:
			p.stream = _streams[sound]
			p.play()
			return

func start_ambience() -> void:
	if not _ambience.playing:
		_ambience.play()

func set_hover(moving: bool) -> void:
	_hover_on = true
	_hover.volume_db = -14.0 if moving else -26.0
	if not _hover.playing:
		_hover.play()

func stop_all() -> void:
	_hover_on = false
	_hover.stop()
	_ambience.stop()
