extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !is_multiplayer_authority(): return
	
	for child in get_children():
		if child is MeshInstance3D:
			child.set_layer_mask_value(2, true)
			child.set_layer_mask_value(1, false)
