#Written by Cason Harrison 2026
class_name Crate
extends AnimatableBody3D

signal arrived(crate: Crate)

const SIZE := 1.5
const PUSH_TIME := 0.42
const PUSH_COOLDOWN := 0.35
var _cooldown := 0.0

var cell := Vector2i.ZERO
var start_cell := Vector2i.ZERO
var room: Room
var moving := false
var docked := false
var _tween: Tween
var _mat := StandardMaterial3D.new()

func _ready() -> void:
	sync_to_physics = true
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(SIZE, SIZE, SIZE)
	shape.shape = box
	add_child(shape)
	_mat.albedo_color = Color(0.72, 0.45, 0.2)
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(SIZE, SIZE, SIZE)
	mesh.mesh = bm
	mesh.material_override = _mat
	add_child(mesh)

func place(c: Vector2i) -> void:
	cell = c
	position = room.cell_to_local(c) + Vector3(0, SIZE / 2.0, 0)

func try_push(dir: Vector2i) -> bool:
	if moving or docked or room == null or _cooldown > 0.0:
		return false
	var target := cell + dir
	if not room.cell_free(target):
		return false
	moving = true
	AudioManager.play("crate_push")
	GameManager.pushes += 1
	_tween = create_tween()
	_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tween.tween_property(self, "position", room.cell_to_local(target) + Vector3(0, SIZE / 2.0, 0), PUSH_TIME)
	_tween.finished.connect(_on_push_finished.bind(target))
	
	return true

func _on_push_finished(target: Vector2i) -> void:
	_cooldown = PUSH_COOLDOWN
	cell = target
	moving = false
	arrived.emit(self)

func reset_to_start() -> void:
	if docked:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	moving = false
	place(start_cell)

func mark_docked() -> void:
	docked = true
	_mat.albedo_color = Color(0.45, 0.6, 0.45)

func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta
