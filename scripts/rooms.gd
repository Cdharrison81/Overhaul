#Written by Cason Harrison 2026
class_name Room
extends Node3D

signal repair_requested(room_index: int)
signal terminal_requested(room_index: int)
signal exit_reached(room_index: int)

const CELL := RoomData.CELL
const WALL_T := 0.6

var index: int = 0
var grid_w: int = 0
var grid_h: int = 0
var solid: Dictionary = {}     # Vector2i -> true for pillar, terminal, repair cells
var marks: Dictionary = {}     # symbol -> Array of Vector2i
var david_cell := Vector2i.ZERO
var _orb_mat: StandardMaterial3D
var door: Door
var _lamp_plate_mat: StandardMaterial3D
var _lamp_repair_mat: StandardMaterial3D

const GATE_OF := {"1": "a", "2": "b", "3": "c"}

var plate_cells: Dictionary = {}   # Vector2i -> plate id ("P", "1", "2", "3")
var plate_mats: Dictionary = {}    # Vector2i -> StandardMaterial3D
var pressed: Dictionary = {}       # Vector2i -> true
var gates: Dictionary = {}         # gate letter -> Gate
var gate_cells: Dictionary = {}    # gate letter -> Vector2i
var crates: Array[Crate] = []

func setup(room_index: int) -> void:
	index = room_index
	var grid: Array = RoomData.GRIDS[index]
	grid_h = grid.size()
	grid_w = String(grid[0]).length()
	for y in grid_h:
		var row: String = grid[y]
		for x in grid_w:
			var c := Vector2i(x, y)
			var ch := row[x]
			if ch == "#" or ch == "T" or ch == "R":
				solid[c] = true
			if ch == "P" or ch == "1" or ch == "2" or ch == "3":
				plate_cells[c] = ch
			if ch == "a" or ch == "b" or ch == "c":
				solid[c] = true
				gate_cells[ch] = c
			if not marks.has(ch):
				marks[ch] = []
			marks[ch].append(c)
	david_cell = marks["D"][0]
	_build_floor()
	_build_walls()
	_build_door()
	_build_pillars()
	_build_gates()
	_build_plates()
	_build_terminal()
	_build_repair()
	_build_nanite()
	_build_crates()
	refresh_visuals()

func cell_to_local(c: Vector2i) -> Vector3:
	return Vector3((c.x - (grid_w - 1) / 2.0) * CELL, 0.0, (c.y - (grid_h - 1) / 2.0) * CELL)

func cell_free(c: Vector2i) -> bool:
	if c.x < 0 or c.y < 0 or c.x >= grid_w or c.y >= grid_h:
		return false
	if solid.has(c):
		return false
	for k in crates:
		if k.cell == c:
			return false
	return true

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	return m

# Makes a box with collision (a StaticBody3D) at pos with the given size.
func _box(pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	body.add_child(shape)
	var mesh := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh.mesh = box_mesh
	mesh.material_override = _mat(color)
	body.add_child(mesh)
	add_child(body)

func _build_floor() -> void:
	var base := Color.html(RoomData.FLOOR_HEX[index])
	for y in grid_h:
		for x in grid_w:
			var tile := MeshInstance3D.new()
			var m := BoxMesh.new()
			m.size = Vector3(CELL - 0.04, 0.06, CELL - 0.04)
			tile.mesh = m
			tile.material_override = _mat(base if (x + y) % 2 == 0 else base.darkened(0.18))
			tile.position = cell_to_local(Vector2i(x, y)) + Vector3(0, -0.03, 0)
			add_child(tile)

func _build_walls() -> void:
	var color := Color(0.22, 0.24, 0.30)
	var hw := grid_w * CELL / 2.0
	var hh := grid_h * CELL / 2.0
	var span := grid_w * CELL + WALL_T * 2.0
	_box(Vector3(0, 1.5, -hh - WALL_T / 2.0), Vector3(span, 3.0, WALL_T), color)   # north (back)
	_box(Vector3(0, 0.6, hh + WALL_T / 2.0), Vector3(span, 1.2, WALL_T), color)     # south (low, so the camera sees in)
	_box(Vector3(-hw - WALL_T / 2.0, 1.5, 0), Vector3(WALL_T, 3.0, grid_h * CELL), color)   # west
	var door_row: int = RoomData.DOOR_ROW[index]
	var ex := hw + WALL_T / 2.0
	if door_row < 0:
		_box(Vector3(ex, 1.5, 0), Vector3(WALL_T, 3.0, grid_h * CELL), color)       # east, no door
		return
	var door_z := cell_to_local(Vector2i(0, door_row)).z
	var gap_top := door_z - CELL / 2.0
	var gap_bot := door_z + CELL / 2.0
	var len_top := gap_top + hh
	var len_bot := hh - gap_bot
	if len_top > 0.01:
		_box(Vector3(ex, 1.5, -hh + len_top / 2.0), Vector3(WALL_T, 3.0, len_top), color)
	if len_bot > 0.01:
		_box(Vector3(ex, 1.5, gap_bot + len_bot / 2.0), Vector3(WALL_T, 3.0, len_bot), color)

func _build_pillars() -> void:
	for c in marks.get("#", []):
		_box(cell_to_local(c) + Vector3(0, 1.2, 0), Vector3(1.8, 2.4, 1.8), Color(0.30, 0.32, 0.37))

func _glow(color: Color) -> StandardMaterial3D:
	var m := _mat(color)
	m.emission_enabled = true
	m.emission = color
	return m

func _build_plates() -> void:
	for c in plate_cells:
		var mat := _glow(Color(1.0, 0.15, 0.1))
		plate_mats[c] = mat
		var mesh := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.7, 0.1, 1.7)
		mesh.mesh = bm
		mesh.material_override = mat
		mesh.position = cell_to_local(c) + Vector3(0, 0.05, 0)
		add_child(mesh)

func _build_terminal() -> void:
	for c in marks.get("T", []):
		var p := cell_to_local(c)
		_box(p + Vector3(0, 0.7, 0), Vector3(1.5, 1.4, 1.0), Color(0.2, 0.22, 0.26))
		var screen := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.1, 0.7, 0.04)
		screen.mesh = bm
		screen.material_override = _glow(Color(0.2, 1.0, 0.5))
		screen.position = p + Vector3(0, 1.0, 0.52)
		add_child(screen)
		var it := Interactable.new()
		it.prompt = "Read Log"
		it.position = p
		add_child(it)
		it.activated.connect(func(): terminal_requested.emit(index))

func _build_repair() -> void:
	_orb_mat = _glow(Color(1.0, 0.45, 0.05))
	for c in marks.get("R", []):
		var p := cell_to_local(c)
		_box(p + Vector3(0, 0.5, 0), Vector3(1.5, 1.0, 1.5), Color(0.25, 0.27, 0.32))
		var orb := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.4
		sm.height = 0.8
		orb.mesh = sm
		orb.material_override = _orb_mat
		orb.position = p + Vector3(0, 1.4, 0)
		add_child(orb)
		var it := Interactable.new()
		it.prompt = "Repair"
		it.position = p
		add_child(it)
		it.activated.connect(func(): repair_requested.emit(index))

func _build_nanite() -> void:
	if GameManager.nanite_found[index]:
		return
	for c in marks.get("N", []):
		var pick := Pickup.new()
		pick.room_index = index
		pick.position = cell_to_local(c)
		add_child(pick)

func refresh_visuals() -> void:
	var green := Color(0.1, 1.0, 0.3)
	var red := Color(1.0, 0.15, 0.1)
	var orange := Color(1.0, 0.45, 0.05)
	for c in plate_mats:
		_set_glow(plate_mats[c], green if pressed.has(c) else red)
	_set_glow(_orb_mat, green if GameManager.repaired[index] else orange)
	if _lamp_plate_mat != null:
		_set_glow(_lamp_plate_mat, green if GameManager.plate_done[index] else red)
		_set_glow(_lamp_repair_mat, green if GameManager.repaired[index] else red)
	if door != null and GameManager.door_open(index):
		door.open()

func _set_glow(m: StandardMaterial3D, c: Color) -> void:
	m.albedo_color = c
	m.emission = c
func _build_crates() -> void:
	for c in marks.get("C", []):
		var k := Crate.new()
		k.room = self
		add_child(k)
		k.start_cell = c
		k.place(c)
		k.arrived.connect(_on_crate_arrived)
		crates.append(k)

func _on_crate_arrived(c: Crate) -> void:
	if not plate_cells.has(c.cell) or pressed.has(c.cell) or c.docked:
		return
	c.mark_docked()
	AudioManager.play("crate_dock")
	pressed[c.cell] = true
	var id: String = plate_cells[c.cell]
	var letter: String = GATE_OF.get(id, "")
	var opened_gate := false
	if letter != "" and gates.has(letter):
		solid.erase(gate_cells[letter])
		gates[letter].open()
		opened_gate = true
	if pressed.size() == plate_cells.size():
		GameManager.plate_done[index] = true
		GameManager.message.emit("All pressure plates engaged - junction powered")
	elif opened_gate:
		GameManager.message.emit("Plate engaged - a bulkhead gate has opened")
	else:
		GameManager.message.emit("Plate engaged")
	GameManager.state_changed.emit()
	refresh_visuals()

func _lamp(pos: Vector3, mat: StandardMaterial3D) -> void:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.1, 0.16, 0.5)
	m.mesh = bm
	m.material_override = mat
	m.position = pos
	add_child(m)

func _build_door() -> void:
	var door_row: int = RoomData.DOOR_ROW[index]
	if door_row < 0:
		return
	var color := Color(0.22, 0.24, 0.30)
	var hw := grid_w * CELL / 2.0
	var ex := hw + WALL_T / 2.0
	var door_z := cell_to_local(Vector2i(0, door_row)).z
	door = Door.new()
	add_child(door)
	door.position = Vector3(ex, Door.HEIGHT / 2.0, door_z)
	_box(Vector3(ex, 2.9, door_z), Vector3(WALL_T, 0.2, CELL), color)          # lintel above the door
	_lamp_plate_mat = _glow(Color(1.0, 0.15, 0.1))
	_lamp_repair_mat = _glow(Color(1.0, 0.15, 0.1))
	_lamp(Vector3(ex - 0.34, 2.9, door_z - 0.45), _lamp_plate_mat)
	_lamp(Vector3(ex - 0.34, 2.9, door_z + 0.45), _lamp_repair_mat)
	# exit corridor beyond the door
	var ax0 := hw + WALL_T
	var alen := 4.0
	var tile := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(alen, 0.06, CELL)
	tile.mesh = tm
	tile.material_override = _mat(Color(0.18, 0.18, 0.22))
	tile.position = Vector3(ax0 + alen / 2.0, -0.03, door_z)
	add_child(tile)
	_box(Vector3(ax0 + alen / 2.0, 0.75, door_z - CELL / 2.0 - WALL_T / 2.0), Vector3(alen, 1.5, WALL_T), color)
	_box(Vector3(ax0 + alen / 2.0, 0.75, door_z + CELL / 2.0 + WALL_T / 2.0), Vector3(alen, 1.5, WALL_T), color)
	_box(Vector3(ax0 + alen + WALL_T / 2.0, 1.5, door_z), Vector3(WALL_T, 3.0, CELL + WALL_T * 2.0), color)
	var trig := Area3D.new()
	trig.collision_layer = 0
	trig.collision_mask = 2
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.6, 2.0, 1.8)
	shape.shape = box
	trig.add_child(shape)
	trig.position = Vector3(ax0 + alen - 1.0, 1.0, door_z)
	add_child(trig)
	trig.body_entered.connect(_on_exit_body_entered)
	
func _build_gates() -> void:
	for letter in gate_cells:
		var g := Gate.new()
		add_child(g)
		g.position = cell_to_local(gate_cells[letter]) + Vector3(0, Gate.HEIGHT / 2.0, 0)
		gates[letter] = g


func _on_exit_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		exit_reached.emit(index)
