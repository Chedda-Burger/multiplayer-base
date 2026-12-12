class_name StateBase extends Node

signal transition(newState : StateBase)


func enter(previousState : StateBase) -> void:
	pass

func update(delta : float) -> void:
	pass
