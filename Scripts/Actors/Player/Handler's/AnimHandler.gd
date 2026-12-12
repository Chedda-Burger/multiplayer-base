class_name PlayerAnimationHandler extends Node

var isCrouching: bool = false

@export var localPlayer: Player = get_parent()
const TEST_EMOTE = preload("uid://b1auxamm2378k")

@onready var playerMesh: MeshInstance3D = $"../CollisionShape3D/MeshInstance3D"

@rpc("any_peer", "call_local", "reliable")
func test_emote() -> void:
	playerMesh.set_surface_override_material(0, TEST_EMOTE)


@rpc("any_peer", "call_local", "reliable")
func test_anim() -> void:
	localPlayer.animationPlayer.play("reset")
	localPlayer.animationPlayer.play("TheoMode")

@rpc("any_peer", "call_local", "reliable")
func emote_boogy_mode() -> void:
	_play_anim("Boggy")
	

func redo_emote() -> void:
	emote_boogy_mode.rpc()

func toggle_crouch() -> void:
	
	if isCrouching:
		_anim_reset.rpc()
	else:
		play_crouch_anim.rpc()
	isCrouching = !isCrouching
	

@rpc("any_peer", "call_local", "reliable")
func play_crouch_anim() -> void:
	_play_anim("PlayerAnim/Crouch")

@rpc("any_peer", "call_local", "reliable")
func _anim_reset() -> void:
	localPlayer.animationPlayer.play("reset")

func _play_anim(animationName : String) -> void:
	localPlayer.animationPlayer.play(animationName)


func tick() -> void:
	if localPlayer.velocity.y > 0:
		localPlayer.animationTree["parameters/State/transition_request"] = "JumpUp"
	elif localPlayer.velocity.y < 0:
		localPlayer.animationTree["parameters/State/transition_request"] = "JumpDown"
	elif localPlayer.velocity == Vector3.ZERO:
		localPlayer.animationTree["parameters/State/transition_request"] = "Idle"
	else:
		localPlayer.animationTree["parameters/State/transition_request"] = "Walk"
		
