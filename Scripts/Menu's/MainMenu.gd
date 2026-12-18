class_name MainMenu extends Control

const SYSTEM_MESSAGE_PREFAB = preload("res://SystemMessage.tscn")

var menuItems

@onready var mainMenu: Control = %MainMenu
@onready var clientMenu: Control = %ClientMenu
@onready var hostMenu: Control = %HostMenu
@onready var settingsMenu: Control = $SettingsMenu
@onready var playerOptionSelectMenu: PlayerOptionSelect = %OptionSelectMenu


@onready var displayElementsCanvasLayer: CanvasLayer = $"../../DisplayElements"
@onready var menuItemsCanvasLayer: CanvasLayer = $"../../MenuItems"



@onready var playButton: Button = $MainMenu/MainMenuVBox/Play
@onready var hostButton: Button = $MainMenu/MainMenuVBox/Host
@onready var gameSettingsButton: Button = $MainMenu/MainMenuVBox/GameSettings
@onready var quickJoinButton: Button = $MainMenu/MainMenuVBox/QuickJoin
@onready var quitButton: Button = $MainMenu/MainMenuVBox/Quit
@onready var backButton: Button = $Back



func _ready() -> void:
	menuItems = [
		mainMenu,
		clientMenu,
		hostMenu,
		settingsMenu,
		playerOptionSelectMenu
	]
	
	_auto_mode_set()
	_change_menu_level(mainMenu)
	
	multiplayer.server_disconnected.connect(_server_disconnected)
	multiplayer.connection_failed.connect(_connection_failed)
	MultiplayerManager.serverShutdown.connect(_server_shutdown)
	
	playButton.pressed.connect(_on_play_pressed)
	hostButton.pressed.connect(_on_host_pressed)
	gameSettingsButton.pressed.connect(_on_settings_pressed)
	quickJoinButton.pressed.connect(_on_quick_join_pressed)
	quitButton.pressed.connect(_on_quit_pressed)
	backButton.pressed.connect(_on_back_pressed)
	


func _spawn_system_message(reason : String, desc : String) -> void:
	var instance = SYSTEM_MESSAGE_PREFAB.instantiate() as SystemMessage
	
	instance.descText = desc
	instance.reasonText = reason
	instance.set_anchors_preset(Control.PRESET_CENTER)
	add_child(instance)



func _auto_mode_set() -> void:
	if OS.has_feature("server") or OS.has_feature("dedicated_server"):
		print("Starting Dedicated Server Automaticlly")
		var data: Dictionary = {
			Enum.SERVER_DATA.LEVEL : Enum.MAPS.DEV,
			Enum.SERVER_DATA.PORT : MultiplayerManager.SERVER_PORT,
			Enum.SERVER_DATA.SPAWN_PLAYER : false,
			Enum.SERVER_DATA.ENVIROMENT : Enum.WORLD_ENVIO.DAY
		}
		
		MultiplayerManager.start_server.call_deferred(data)


func _change_menu_level(newLevel : Control) -> void:
	for menu in menuItems:
		menu.hide()
	
	newLevel.show()
	
	backButton.visible = true if newLevel != mainMenu and newLevel != playerOptionSelectMenu else false


func set_canvas_items_visibility(newState : bool) -> void:
	displayElementsCanvasLayer.visible = newState
	menuItemsCanvasLayer.visible = newState


func prompt_for_player_data() -> void:
	_change_menu_level(playerOptionSelectMenu)

#region Signal Functions

func _server_disconnected() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	var reason: String = "Server Connection Issues: Error "
	var desc: String = ":0"
	
	_spawn_system_message(reason, desc)
	set_canvas_items_visibility(true)
	self.show()
	_change_menu_level(mainMenu)
	

func _server_shutdown() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	print("signal recieved")
	var reason: String = "Server Shutdown"
	var desc: String = "Please try again if this still persists update game to latest version or remove the modifications you did "
	
	_spawn_system_message(reason, desc)
	set_canvas_items_visibility(true)
	self.show()
	#MultiplayerManager.serverShutDown = false

func _connection_failed() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	var reason: String = "Unable to reach Server"
	var desc: String = "The game instance is unable to reach the server, please check your network connection and try again"
	
	print("Failed Connection")
	
	
	_spawn_system_message(reason, desc)
	set_canvas_items_visibility(true)

func _on_settings_pressed() -> void:
	_change_menu_level(settingsMenu)

func _on_play_pressed() -> void:
	_change_menu_level(clientMenu)

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_back_pressed() -> void:
	_change_menu_level(mainMenu)

func _on_host_pressed() -> void:
	_change_menu_level(hostMenu)

func _on_quick_join_pressed() -> void:
	MultiplayerManager.join_server.call_deferred("127.0.0.1")
	#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	prompt_for_player_data()

#endregion
