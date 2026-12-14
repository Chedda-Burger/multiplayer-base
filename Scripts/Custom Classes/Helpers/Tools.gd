class_name Tools


static func check_string_for_numbers(string : String) -> bool:
	var intValueAsString: String = str(int(string))
	var strLength: int = string.length()
	var result: bool = strLength == intValueAsString.length()
	
	return result


static func client_have_permissions(playerId : int) -> bool:
	var result: bool = MultiplayerManager.serverStoredPlayerData[playerId][Enum.PLAYER_DATA.COMMAND_ACCESS]
	return result
