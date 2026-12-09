class_name PlayerInventoryManager extends Node

var inventory: Dictionary

@export var maxItems: int = 16


func _ready() -> void:
	if !is_multiplayer_authority(): return
	
	

func add_item(itemId : Enum.ITEM) -> void:
	var itemData = Global.itemData[itemId]
