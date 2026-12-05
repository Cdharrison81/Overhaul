#Written by Cason Harrison 2026
class_name TerminalUI
extends CanvasLayer

signal closed

const ROUNDS := 3
const GREEN := Color("7dffb0")
const RED := Color("ff6b6b")
const COLORS := {
	"FITZ": "ff9f43",
	"MONTY": "54d6f0",
	"DART": "f5f5f5",
	"DAVID": "7dffb0",
}

var _title: Label
var _status: Label
var _hack_box: VBoxContainer
var _target: Label
var _grid: GridContainer
var _log_box: VBoxContainer
var _log_text: RichTextLabel
var _room := 0
var _round := 0
var _answer := ""
var _token := 0
var _reveal: Tween


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("terminal_ui")
	_build()
	hide()


func _label(t: String, size: int) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", GREEN)
	return l


func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.78)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(880, 560)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("07120d")
	style.border_color = GREEN
	style.set_border_width_all(2)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	panel.add_child(col)

	_title = _label("", 26)
	col.add_child(_title)
	_status = _label("", 16)
	col.add_child(_status)

	# ---- hack phase ----
	_hack_box = VBoxContainer.new()
	_hack_box.add_theme_constant_override("separation", 22)
	_hack_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_hack_box)
	_target = _label("", 38)
	_target.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hack_box.add_child(_target)
	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	_hack_box.add_child(_grid)

	# ---- log phase ----
	_log_box = VBoxContainer.new()
	_log_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_log_box)
	_log_text = RichTextLabel.new()
	_log_text.bbcode_enabled = true
	_log_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log_text.add_theme_font_size_override("normal_font_size", 20)
	_log_text.add_theme_font_size_override("bold_font_size", 20)
	_log_text.add_theme_color_override("default_color", GREEN)
	_log_box.add_child(_log_text)

	var close_btn := Button.new()
	close_btn.text = "Close (Esc)"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.pressed.connect(close_terminal)
	col.add_child(close_btn)


# ---------------- public ----------------
func open(room_index: int) -> void:
	_room = room_index
	_round = 0
	_token += 1
	show()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if GameManager.log_unlocked[_room]:
		_show_log()
	else:
		_start_hack()


func close_terminal() -> void:
	_token += 1
	if _reveal:
		_reveal.kill()
	hide()
	get_tree().paused = false
	closed.emit()


#hack
func _start_hack() -> void:
	_log_box.hide()
	_hack_box.show()
	_title.text = "TERMINAL %d - ACCESS LOCKED" % (_room + 1)
	_new_round(false)


func _new_round(denied: bool) -> void:
	_token += 1
	var t := _token
	if denied:
		_status.text = "ACCESS DENIED - new signal. Lock %d / %d" % [_round + 1, ROUNDS]
		_status.add_theme_color_override("font_color", RED)
	else:
		_status.text = "Signal lock %d / %d - memorize the code" % [_round + 1, ROUNDS]
		_status.add_theme_color_override("font_color", GREEN)

	var prefix := "%02X" % (randi() % 256)
	var codes: Array[String] = []
	while codes.size() < 6:
		var c := "%s-%02X" % [prefix, randi() % 256]
		if not codes.has(c):
			codes.append(c)
	_answer = codes[0]
	codes.shuffle()

	for child in _grid.get_children():
		child.queue_free()
	for c in codes:
		var b := Button.new()
		b.text = c
		b.disabled = true
		b.custom_minimum_size = Vector2(250, 70)
		b.add_theme_font_size_override("font_size", 28)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_on_pick.bind(c))
		_grid.add_child(b)

	_target.text = "MEMORIZE:  " + _answer
	await get_tree().create_timer(2.0).timeout
	if t != _token:
		return
	_target.text = "SELECT THE SIGNAL"
	for b in _grid.get_children():
		if b is Button:
			b.disabled = false


func _on_pick(code: String) -> void:
	if code == _answer:
		AudioManager.play("ui_click")
		_round += 1
		if _round >= ROUNDS:
			_unlock()
		else:
			_new_round(false)
	else:
		AudioManager.play("error")
		_new_round(true)


func _unlock() -> void:
	_token += 1
	GameManager.log_unlocked[_room] = true
	AudioManager.play("terminal_access")
	_show_log()


#log 
func _show_log() -> void:
	_hack_box.hide()
	_log_box.show()
	var entry: Dictionary = RoomData.LOGS[_room]
	_title.text = entry["title"]
	_status.text = "ACCESS GRANTED   |   Space: show all   |   Mouse wheel: scroll   |   Esc: close"
	_status.add_theme_color_override("font_color", GREEN)

	var out := ""
	for line in String(entry["text"]).split("\n"):
		out += _format(line) + "\n"
	_log_text.text = out
	_log_text.visible_ratio = 0.0
	if _reveal:
		_reveal.kill()
	_reveal = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_reveal.tween_property(_log_text, "visible_ratio", 1.0, clampf(out.length() * 0.01, 3.0, 8.0))


func _format(line: String) -> String:
	line = line.replace("[", "[lb]")
	var i := line.find(":")
	if i > 0 and i < 8:
		var who := line.substr(0, i)
		if COLORS.has(who):
			return "[color=#%s][b]%s[/b][/color]%s" % [COLORS[who], who, line.substr(i)]
	return line


func _skip() -> void:
	if _reveal:
		_reveal.kill()
	_log_text.visible_ratio = 1.0


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		close_terminal()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept") and _log_box.visible:
		_skip()
		get_viewport().set_input_as_handled()
