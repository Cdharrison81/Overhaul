#Written by Cason Harrison 2026
extends CharacterBody3D
class_name Player

@export var speed: float = 5.0
const HOVER_Y := 0.6

func _physics_process(_delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = Vector3(dir.x, 0.0, dir.y) * speed
	move_and_slide()
	AudioManager.set_hover(dir.length() > 0.1)
	global_position.y = HOVER_Y
	_try_push(dir)
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		var it := nearest_interactable()
		if it != null:
			it.activate()

func nearest_interactable() -> Interactable:
	var best: Interactable = null
	var best_d := INF
	for n in get_tree().get_nodes_in_group("interactable"):
		var it := n as Interactable
		if it == null:
			continue
		var d := Vector2(global_position.x - it.global_position.x, global_position.z - it.global_position.z).length()
		if d <= it.reach and d < best_d:
			best = it
			best_d = d
	return best
func _try_push(dir: Vector2) -> void:
	if dir.length() < 0.1:
		return
	for i in get_slide_collision_count():
		var crate := get_slide_collision(i).get_collider() as Crate
		if crate == null:
			continue
		var d := crate.global_position - global_position
		var push := Vector2i.ZERO
		if abs(d.x) > abs(d.z) * 1.2 and abs(d.z) < 0.95:
			push = Vector2i(1 if d.x > 0 else -1, 0)
		elif abs(d.z) > abs(d.x) * 1.2 and abs(d.x) < 0.95:
			push = Vector2i(0, 1 if d.z > 0 else -1)
		if push != Vector2i.ZERO and Vector2(push).dot(dir.normalized()) > 0.5:
			crate.try_push(push)
