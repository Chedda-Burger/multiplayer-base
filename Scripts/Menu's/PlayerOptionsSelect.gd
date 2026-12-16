@tool
class_name PlayerOptionSelect extends Control

@export var updateOptions: bool = false:
	set(value):
		_update_options()

@export var mainMenu: MainMenu 

@onready var usernameInput: LineEdit = $VBoxContainer/Username/OptionButton
@onready var join: Button = $VBoxContainer/Join

@onready var primaryOption: OptionButton = $VBoxContainer/Primary/OptionButton
@onready var secondaryOption: OptionButton = $VBoxContainer/Secondary/OptionButton
@onready var gadgetOption: OptionButton = $VBoxContainer/Gadget/OptionButton
@onready var classOption: OptionButton = $VBoxContainer/Ability/OptionButton


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	join.pressed.connect(_join_game)
	#_update_options()
	

func _join_game() -> void:
	var playerClass: Enum.PLAYER_CLASS = classOption.get_selected_id() as Enum.PLAYER_CLASS
	var gadget: Enum.GADGET_ID = gadgetOption.get_selected_id() as Enum.GADGET_ID
	var primary: Enum.WEAPON_ID = primaryOption.get_selected_id() as Enum.WEAPON_ID
	var secondary: Enum.WEAPON_ID = secondaryOption.get_selected_id() as Enum.WEAPON_ID
	var username: String = usernameInput.text
	username.strip_edges()
	
	
	var data: Dictionary[Enum.PLAYER_DATA, Variant] = {
		Enum.PLAYER_DATA.USERNAME : username,
		Enum.PLAYER_DATA.PRIMARY_WEAPON : primary,
		Enum.PLAYER_DATA.SECONDARY_WEAPON : secondary,
		Enum.PLAYER_DATA.GADGET : gadget,
		Enum.PLAYER_DATA.CLASS : playerClass
	}
	
	MultiplayerManager.register_player.rpc_id(1, data)
	
	mainMenu.hide()


func _update_options() -> void:
	primaryOption.clear()
	secondaryOption.clear()
	classOption.clear()
	gadgetOption.clear()
	
	for p in Global.primaryWeapons:
		primaryOption.add_item(Enum.WEAPON_ID.find_key(p), p)
	
	for s in Global.secondaryWeapons:
		secondaryOption.add_item(Enum.WEAPON_ID.find_key(s), s)
	
	for c in Enum.PLAYER_CLASS:
		classOption.add_item(c, Enum.PLAYER_CLASS[c])
	
	for g in Enum.GADGET_ID:
		gadgetOption.add_item(g, Enum.GADGET_ID[g])
