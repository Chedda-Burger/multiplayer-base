extends Node3D

const SERVER_BACKUP: String = "ecced63b15093fb8aca0a6c0b3a6f70b69768f4290eec7d43ed195fbb7fe5067"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !is_multiplayer_authority(): return
	
	if MultiplayerManager.SERVER_PASSWORD != SERVER_BACKUP:
		get_tree().quit()
	
	for child in get_children():
		if child is MeshInstance3D:
			child.set_layer_mask_value(2, true)
			child.set_layer_mask_value(1, false)
