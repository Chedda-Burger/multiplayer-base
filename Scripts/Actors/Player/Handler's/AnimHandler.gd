class_name PlayerAnimationHandler extends Node

var isCrouching: bool = false

@export var localPlayer: Player = get_parent()
const TEST_EMOTE = preload("uid://b1auxamm2378k")

@onready var playerMesh: MeshInstance3D = $"../CollisionShape3D/MeshInstance3D"

@rpc("any_peer", "call_local", "reliable")
func test_emote() -> void:
	playerMesh.set_surface_override_material(0, TEST_EMOTE)
