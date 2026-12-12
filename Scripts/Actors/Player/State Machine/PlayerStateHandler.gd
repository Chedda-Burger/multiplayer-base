class_name PlayerStateHandler extends Node

@export var localPlayer: Player = get_parent()

@export var currentState: StateBase

var states: Dictionary[String, StateBase]

func _ready() -> void:
	if !is_multiplayer_authority(): return
	
	for child in get_children():
		if child is StateBase:
			states[child.name] = child
			child.transition.connect(onTransition)
		else:
			Global.throw_error(Enum.ERROR_CODES.ERR_INVALID_CHILD, "Player State machine contains invalid child. child node is not of base -> StateBase.")



func onTransition() -> void:
	pass
