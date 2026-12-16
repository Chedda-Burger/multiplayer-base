class_name CommandHandler extends Node

const NETWORK_COMMAND_HANDLER = preload("uid://4ufqloh7gpql")

var clientCommands: Dictionary[String, Callable] = {}
var cmdAliases: PackedStringArray = []
var UIHandler: CommandUI
var networkCommandHandler: NetworkCommandHandler


func _ready() -> void:
	Global.commandHandler = self
	
	networkCommandHandler = NETWORK_COMMAND_HANDLER.new()
	networkCommandHandler.localClientCommandHandler = self
	add_child(networkCommandHandler)
	
	register_command(["help"], _command_help)
	register_command(["tp", "teleport"], _command_player_teleport)
	register_command(["freecam", "noclip"], _command_player_freecam)
	register_command(["weapon-help", "help-w"], _command_weapon_help)
	register_command(["give"], _command_give_player_weapon)
	register_command(["-m", "toggle-mouse"], _command_toggle_mouse)
	register_command(["-env", "change-env"], _command_change_environment)
	register_command(["verify-self"], _command_verify_user)
	register_command(["-h", "set-health"], _command_set_player_health)



func log_text(text: String, colour : Color) -> void:
	UIHandler.log_text(text, colour)


func register_command(command_name: PackedStringArray, ClientSideCallable: Callable) -> void:
	for i in range(command_name.size()):
		clientCommands[command_name[i]] = ClientSideCallable
		
	cmdAliases.push_back(str(command_name))


func has_command(command : String) -> bool:
	var result: bool = clientCommands.has(command)
	return result


func get_command_arg_count(command : String) -> int:
	var result: int = clientCommands[command].get_argument_count()
	return result


func does_command_have_args(command : String) -> bool:
	var argCount: int = clientCommands[command].get_argument_count()
	var result = true if argCount >= 1 else false
	return result


func call_command(command : String) -> void:
	clientCommands[command].call()


func call_command_with_args(command : String, args : PackedStringArray) -> void:
	clientCommands[command].call(args)


#region Commands

func _test_emote() -> void:
	log_text("Running Test Command", Color.CYAN)
	Global.clientPlayer.playerAnimHandler.test_emote.rpc()


func _command_toggle_mouse() -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _command_help() -> void:
	log_text("Available commands: \n(Aliases are listed on the same row)", Color.CYAN)
	for cmd in cmdAliases:
		log_text("- " + cmd, Color.CYAN)


func _command_weapon_help() -> void:
	log_text("Avaliable weapons:", Color.CYAN)
	for w in Enum.WEAPON_ID:
		var key: int = Enum.WEAPON_ID.get(w)
		log_text(str(w, " : ", key), Color.CYAN)


func _command_player_teleport(args : PackedStringArray) -> void:
	if args.size() != 3:
		log_text("Expected 3 float arguments for the command", Color.RED)
		return
	
	var new_pos : Vector3 = Vector3(float(args[0]), float(args[1]), float(args[2]))
	
	for i in 3:
		if args[i].contains("+") or args[i].contains("-"):
			new_pos[i] = Global.clientPlayer.global_position[i] + float(args[i])
	
	Global.clientPlayer.global_position = new_pos
	log_text("Successfully teleported the player to: " + str(new_pos), Color.CYAN)


func _command_player_freecam() -> void:
	pass
	#player.freecamActive = !player.freecamActive
	#log_text("Player freecam is now: " + str("Active" if player.freecamActive else "Inactive"), Color.CYAN)


func _command_give_player_weapon(args : PackedStringArray) -> void:
	if args.size() != 1:
		log_text(str("Expected 1 argument but recieved ", args.size(), " instead"), Color.RED)
		return
	
	var newWeapon: int = int(args[0])
	var keyName: String = Enum.WEAPON_ID.find_key(newWeapon)
	
	if Enum.WEAPON_ID.find_key(newWeapon):
		MultiplayerManager.player_request_weapon_change.rpc_id(1, newWeapon)
		
		log_text(str("Giving ", keyName," with the WEAPON_ID of ", newWeapon), Color.CYAN)
	else:
		log_text(str("Unkown weapon: ", newWeapon), Color.RED)


func _command_set_player_health(args : PackedStringArray) -> void:
	var newHealth = args[0] as float
	print(typeof(newHealth), " : ", newHealth)
	networkCommandHandler.change_health.rpc_id(1, newHealth)


func _command_change_environment(args : PackedStringArray) -> void:
	var value: String = args[0]
	
	if Tools.check_string_for_numbers(value):
		var newEnv: int = int(value)
		for envKey in Enum.WORLD_ENVIO:
			var env: Enum.WORLD_ENVIO = Enum.WORLD_ENVIO[envKey]
			
			if newEnv == env:
				Global.changeEnvio.emit(env)
				log_text("Changing envioment to " + str(envKey), Color.CYAN)
				return
	else:
		value = value.to_lower()
		match(value):
			"morning":
				Global.changeEnvio.emit(Enum.WORLD_ENVIO.MORNING)
				log_text(str("Changing envioment to ", value), Color.CYAN)
				return
			"day", "midday", "daytime":
				Global.changeEnvio.emit(Enum.WORLD_ENVIO.DAY)
				log_text(str("Changing envioment to ", value), Color.CYAN)
				return
			"night":
				Global.changeEnvio.emit(Enum.WORLD_ENVIO.NIGHT)
				log_text(str("Changing envioment to ", value), Color.CYAN)
				return
			"space":
				Global.changeEnvio.emit(Enum.WORLD_ENVIO.SPACE)
				log_text(str("Changing envioment to ", value), Color.CYAN)
				return
			"alien":
				Global.changeEnvio.emit(Enum.WORLD_ENVIO.ALIEN)
				log_text(str("Changing envioment to ", value), Color.CYAN)
				return
		
	log_text(str("Invalid envioment selected. Please try Again"), Color.RED)


func _command_verify_user() -> void:
	var pw: String = await UIHandler.prompt_for_password()
	
	
	##This if statment is for local client feedback. The server will still compared values as it is the source of truth
	if pw.sha256_text() == MultiplayerManager.SERVER_PASSWORD:
		networkCommandHandler.verify_user.rpc_id(1, pw)
		log_text("Password has been accepted.", Color.WEB_GREEN)
	else:
		log_text("Invalid Password. Please run the command again", Color.RED)
	

#endregion
