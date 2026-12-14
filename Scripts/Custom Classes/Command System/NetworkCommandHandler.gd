class_name NetworkCommandHandler extends Node

@onready var localClientCommandHandler: CommandHandler 


func log_text(text: String, colour : Color) -> void:
	localClientCommandHandler.log_text(text, colour)


@rpc("any_peer", "call_remote", "reliable")
func verify_user(pw : String) -> void:
	var hashedPW: String = pw.sha256_text()
	var requestFrom: int = multiplayer.get_remote_sender_id()
	
	
	if hashedPW == MultiplayerManager.SERVER_PASSWORD:
		MultiplayerManager.serverData[Enum.PLAYER_DATA.COMMAND_ACCESS] = true
