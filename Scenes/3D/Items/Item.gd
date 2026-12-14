class_name Item extends RigidBody3D

@export var itemId: Enum.ITEM

@export var itemClass: Enum.ITEM_CLASS


func collect(player : Player) -> void:
	player.playerInventoryManager.add_item(itemId)

func load_item_data(item) -> void:
	pass
