#Written by Cason Harrison 2026
extends Camera3D

@export var target: Node3D
@export var offset := Vector3(0.0, 13.0, 8.5)

func _process(delta: float) -> void:
	if target == null:
		return
	var focus := target.global_position
	global_position = global_position.lerp(focus + offset, clampf(delta * 6.0, 0.0, 1.0))
	look_at(focus, Vector3.UP)
