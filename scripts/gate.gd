#Written by Cason Harrison 2026
class_name Gate
extends AnimatableBody3D

const HEIGHT := 2.4
const SIZE := 1.9

var is_open := false

func _ready() -> void:
	sync_to_physics = true
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(SIZE, HEIGHT, SIZE)
	shape.shape = box
	add_child(shape)
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(SIZE, HEIGHT, SIZE)
	mesh.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.45, 0.1)
	mat.emission_enabled = true
	mat.emission = Color(0.85, 0.45, 0.1)
	mat.emission_energy_multiplier = 0.6
	mesh.material_override = mat
	add_child(mesh)

func open() -> void:
	if is_open:
		return
	is_open = true
	AudioManager.play("door_open")
	var tw := create_tween()
	tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(self, "position:y", position.y - 2.6, 1.0).set_trans(Tween.TRANS_SINE)
