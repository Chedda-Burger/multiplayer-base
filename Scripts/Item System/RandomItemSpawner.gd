class_name RandomItemGen extends Node

@export var amount: int

@export var width: float
@export var length: float
@export var height: float

func _ready() -> void:
	for item in amount:
		var x = randf_range(-width, width)
		var y = randf_range(-length , length)
		var z = randf_range(-height , height)
		
		var spawnPos: Vector3 = Vector3(x, y, z)
