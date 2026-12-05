#Written by Cason Harrison 2026
class_name Interactable
extends Node3D

signal activated

var prompt: String = "Interact"
var reach: float = 3.1

func _ready() -> void:
	add_to_group("interactable")

func activate() -> void:
	activated.emit()
