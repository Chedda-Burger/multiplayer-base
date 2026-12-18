class_name Grenade extends GadgetBase


static func spawn_item(gadget : PackedScene) -> void:
	var gadgetInst: Node3D = 
	Global.gameController.throwables.add_child()
