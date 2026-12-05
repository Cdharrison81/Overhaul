#Written by Cason Harrison 2026
class_name Pickup
extends Area3D

var room_index: int = 0
var _visual: Node3D
var _time: float = 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2          # David is on layer 2
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.8
	shape.shape = sphere
	add_child(shape)
	_visual = Node3D.new()
	_visual.position = Vector3(0, 0.9, 0)
	add_child(_visual)
	var mesh := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.28
	sm.height = 0.56
	mesh.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.85, 0.2)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.85, 0.2)
	mesh.material_override = mat
	_visual.add_child(mesh)
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_time += delta
	_visual.rotate_y(delta * 2.0)
	_visual.position.y = 0.9 + sin(_time * 2.5) * 0.1

func _on_body_entered(body: Node3D) -> void:
	if not body is CharacterBody3D:
		return
	GameManager.nanite_found[room_index] = true
	GameManager.message.emit("Reconstructive Nanite acquired")
	GameManager.state_changed.emit()
	queue_free()
