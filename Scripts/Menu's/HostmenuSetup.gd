@tool
extends Control

@export var menuController: MainMenu
@export var updateOptions: bool = false:
	set(value):
		update_selectors()


@onready var hostButton: Button = $VBoxContainer/HostButton

@onready var portInput: LineEdit = $VBoxContainer/Port/PortInput
@onready var checkButton: CheckButton = $VBoxContainer/SpawnPlayer/CheckButton

@onready var mapSelector: OptionButton = $VBoxContainer/MapSelect/Map
@onready var envioSelector: OptionButton = $VBoxContainer/EnvoimentSelect/Envoiment

var mapNames: Dictionary[Enum.MAPS, String] = {
	Enum.MAPS.DEV : "Dev Level",
	Enum.MAPS.MAIN : "Main Level"
}

var envoimentNames: Dictionary[Enum.WORLD_ENVIO, String] = {
	Enum.WORLD_ENVIO.MORNING : "Morning",
	Enum.WORLD_ENVIO.DAY : "Daytime",
	Enum.WORLD_ENVIO.NIGHT : "Nightime",
	Enum.WORLD_ENVIO.SPACE : "Space",
	Enum.WORLD_ENVIO.ALIEN : "Alien",
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hostButton.pressed.connect(_on_host_pressed)
	
	update_selectors()

func _on_host_pressed() -> void:
	var map = mapSelector.selected as Enum.MAPS
	var port: int = int(portInput.text)
	var spawnPlayer: bool = checkButton.button_pressed
	var enviromentOptionKey: int = envioSelector.selected
	var enviroment: Enum.WORLD_ENVIO = envioSelector.get_item_id(enviromentOptionKey) as Enum.WORLD_ENVIO
	var data: Dictionary[Enum.SERVER_DATA, Variant] = {
		Enum.SERVER_DATA.LEVEL : map,
		Enum.SERVER_DATA.PORT : port,
		Enum.SERVER_DATA.SPAWN_PLAYER : spawnPlayer, 
		Enum.SERVER_DATA.ENVIROMENT : enviroment,
	}
	
	if spawnPlayer:
		menuController.prompt_for_player_data()
	else:
		menuController.hide()
	
	MultiplayerManager.start_server.call_deferred(data)


func update_selectors() -> void:
	mapSelector.clear()
	envioSelector.clear()
	
	for map in Enum.MAPS:
		var key: int = Enum.MAPS.get(map)
		var mapName: String = mapNames[key]
		mapSelector.add_item(mapName, key)
	
	for envio in Enum.WORLD_ENVIO:
		var key: int = Enum.WORLD_ENVIO.get(envio)
		var envioName: String = envoimentNames[key]
		envioSelector.add_item(envioName, key)
