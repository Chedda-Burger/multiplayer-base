class_name NetworkCommandHandler extends Node

@onready var localClientCommandHandler: CommandHandler 


func log_text(text: String, colour : Color) -> void:
	localClientCommandHandler.log_text(text, colour)
	print(text)


@rpc("any_peer", "call_local", "reliable")
func verify_user(pw : String) -> void:
	var hashedPW: String = pw.sha256_text()
	var requestFrom: int = multiplayer.get_remote_sender_id()
	
	
	if hashedPW == MultiplayerManager.SERVER_PASSWORD:
		MultiplayerManager.serverStoredPlayerData[requestFrom][Enum.PLAYER_DATA.COMMAND_ACCESS] = true
		print("password Accepted from client ", requestFrom)
		

@rpc("any_peer", "call_local", "reliable")
func change_health(newHealth : float) -> void:
	var requestFrom: int = multiplayer.get_remote_sender_id()
	
	if Tools.client_have_permissions(requestFrom):
		MultiplayerManager.set_player_server_data(requestFrom, newHealth, Enum.PLAYER_DATA.HEALTH)
		MultiplayerManager.update_health.rpc_id(requestFrom, newHealth)
	else:
		print("no")
	
