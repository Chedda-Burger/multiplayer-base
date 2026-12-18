@warning_ignore_start("unused_signal")
extends Node


signal serverChangeLevel(level : Enum.MAPS)
signal chatRecieved(chat : String)
signal updateSharedPlayerData(data : Dictionary)
signal spawnNewPlayer(peerId : int)
signal serverShutdown()

const SERVER_PORT: int = 39286
const SERVER_PASSWORD: String = "ecced63b15093fb8aca0a6c0b3a6f70b69768f4290eec7d43ed195fbb7fe5067"
const classHealth: Dictionary[Enum.PLAYER_CLASS, int] = {
	Enum.PLAYER_CLASS.LIGHT : 100,
	Enum.PLAYER_CLASS.MEDIUM : 125,
	Enum.PLAYER_CLASS.HEAVY : 150,
}

var serverDamageMulti: float = 1.0
var serverStoredPlayerData: Dictionary[int, Dictionary]
var serverData: Dictionary[Enum.SERVER_DATA, Variant]

var usedUsernames: Array[String] = [
	"System",
	"Theo"
]

func _ready() -> void:
	multiplayer.peer_connected.connect(_server_handle_player_join)
	multiplayer.peer_disconnected.connect(_server_handle_player_leave)


func get_player_from_id(playerId : int) -> Player:
	for player in get_tree().get_nodes_in_group("Players"):
		if player.name == str(playerId):
			return player
	return null


func get_player_weapon(playerId : int) -> Enum.WEAPON_ID:
	var result: Enum.WEAPON_ID = serverStoredPlayerData[playerId][Enum.PLAYER_DATA.ACTIVE_WEAPON]
	return result


func get_player_health(playerId : int) -> float:
	var result: float = serverStoredPlayerData[playerId][Enum.PLAYER_DATA.HEALTH]
	return result


func generate_random_username() -> String:
	var result: String
	var nameStarter: Array[String] = [
		"The Great ",
		"Schitzo ",
		"Schitzophrenic ",
		"SCP-",
		"Sweet and Sour ",
		"Meowing ",
	]
	
	var nameEnds: Array[String] = [
		"Tweaker",
		"Schitzo",
		"Schitzophrenic",
		"Barber",
		"Calculator",
		"Calendar",
		"Mister Maker",
	]
	
	result = nameStarter.pick_random() + nameEnds.pick_random()
	
	return result


func _profanity_check_text(text : String) -> String:
	var result: String = text
	
	if text.containsn("nigga") or text.containsn("nigger"):
		result = ""
	
	return result


func check_username(username : String) -> String:
	username = _profanity_check_text(username)
	
	if username.is_empty():
		username = generate_random_username()
	
	while username in usedUsernames:
		username = generate_random_username()
	
	usedUsernames.append(username)
	
	return username


func start_server(data : Dictionary) -> void:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: Error = peer.create_server(SERVER_PORT)
	var level: Enum.MAPS = data[Enum.SERVER_DATA.LEVEL]
	var spawnPlayer: bool = data[Enum.SERVER_DATA.SPAWN_PLAYER]
	var enviroment: Enum.WORLD_ENVIO = data[Enum.SERVER_DATA.ENVIROMENT]
	
	if err != OK:
		var errCode: Enum.ERROR_CODES = Enum.ERROR_CODES.ERR_FAILED_TO_START_SERVER
		Global.throw_error(errCode, "%s" % err)
		return
	
	multiplayer.multiplayer_peer = peer
	serverData = data
	
	serverChangeLevel.emit(level)
	Global.changeEnvio.emit(enviroment)
	
	if spawnPlayer:
		create_player_data(1)
	
	print("Server started on port ", SERVER_PORT)
	push_warning("I am Server!!")


func join_server(ip : String, port : int = SERVER_PORT) -> void:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: Error = peer.create_client(ip, port)
	
	if err != OK:
		push_error("Failed to connect: %s" % err)
		return
	
	multiplayer.multiplayer_peer = peer


func create_player_data(peerId : int) -> void:
	serverStoredPlayerData[peerId] = {
		Enum.PLAYER_DATA.HEALTH : 100,
		Enum.PLAYER_DATA.KILLS : 0,
		Enum.PLAYER_DATA.DEATHS : 0,
		Enum.PLAYER_DATA.SCORE : 0,
		Enum.PLAYER_DATA.AMMO : 0,
		Enum.PLAYER_DATA.USERNAME : "",
		Enum.PLAYER_DATA.LIFE_ID : 0,
		Enum.PLAYER_DATA.PRIMARY_WEAPON : Enum.WEAPON_ID.AK_47,
		Enum.PLAYER_DATA.SECONDARY_WEAPON : Enum.WEAPON_ID.SMG12,
		Enum.PLAYER_DATA.GADGET : Enum.GADGET_ID.GRENADE,
		Enum.PLAYER_DATA.CLASS : Enum.PLAYER_CLASS.LIGHT,
		Enum.PLAYER_DATA.ACTIVE_WEAPON : Enum.WEAPON_ID.AK_47,
		Enum.PLAYER_DATA.INVENTORY : {},
		Enum.PLAYER_DATA.COMMAND_ACCESS : false,
	}
	
	print("created data for player with id: ", peerId, " with all player data now being = ", serverStoredPlayerData)


func _kick_player(peerId : int) -> void:
	if peerId == 1 and multiplayer.is_server():
		multiplayer.multiplayer_peer.close()
		#serverShutdown.emit()
		return
	
	
	multiplayer.multiplayer_peer.disconnect_peer(peerId)


func _server_handle_player_join(peerId : int) -> void:
	if !multiplayer.is_server():
		multiplayer.peer_connected.disconnect(_server_handle_player_join)
		return
	
	var data: Dictionary[Enum.SERVER_DATA, Variant] = {
		Enum.SERVER_DATA.ENVIROMENT : serverData[Enum.SERVER_DATA.ENVIROMENT]
	}
	
	create_player_data(peerId)
	_sync_game_data.rpc_id(peerId, data)


func _server_handle_player_leave(peerId : int) -> void:
	if !multiplayer.is_server():
		multiplayer.peer_disconnected.disconnect(_server_handle_player_leave)
		return
	
	serverStoredPlayerData.erase(peerId)


func set_player_server_data(playerId : int, newValue : Variant, key : Enum.PLAYER_DATA) -> void:
	serverStoredPlayerData[playerId][key] = newValue


func _handle_player_hit(shootingPlayerId : int, hitPlayerId : int) -> void:
	var weapon: Enum.WEAPON_ID = get_player_weapon(shootingPlayerId)
	var weaponDamage: float = WeaponData.get_weapon_damage(weapon)
	var hitPlayerCurHealth: float = get_player_health(hitPlayerId)
	var hitPlayerNewHealth: float = hitPlayerCurHealth - (weaponDamage * serverDamageMulti)
	
	set_player_server_data(hitPlayerId, hitPlayerNewHealth, Enum.PLAYER_DATA.HEALTH)
	update_health.rpc_id(hitPlayerId, hitPlayerNewHealth)


@rpc("any_peer", "call_local", "unreliable")
func player_request_weapon_change(newWeapon : Enum.WEAPON_ID) -> void:
	if !Enum.WEAPON_ID.find_key(newWeapon): print("code fails here line 102"); return
	if !Global.weaponData.has(newWeapon): print("code fails here line 103"); return
	if serverData[Enum.SERVER_DATA.LEVEL] != Enum.MAPS.DEV: print("code fails here line 104"); return
	
	var playerId: int = multiplayer.get_remote_sender_id()
	print(" giving new weapon to player: ", playerId)


@rpc("any_peer", "call_local", "reliable")
func server_handle_hit() -> void:
	var senderId: int = multiplayer.get_remote_sender_id()
	var player: Player = get_player_from_id(senderId)
	var results: Dictionary = player.weaponManager.perform_hitscan()
	
	if results.is_empty(): return
	
	var collider: Node3D = results.get("collider")
	
	if collider is Player:
		var hitPlayerId: int = int(collider.name)
		_handle_player_hit(senderId, hitPlayerId)
	else:
		var hitPosition: Vector3 = results.get("position")
		var hitNormal: Vector3 = results.get("normal")
		var hitObjectPath: NodePath = get_path_to(collider)
		
		Global.gameController.request_bullet_decal_spawn.rpc(hitPosition, hitNormal, hitObjectPath)


@rpc("any_peer", "call_local", "reliable")
func register_player(data : Dictionary[Enum.PLAYER_DATA, Variant]) -> void:
	var senderId: int = multiplayer.get_remote_sender_id()
	var username: String = data[Enum.PLAYER_DATA.USERNAME]
	var playerClass: Enum.PLAYER_CLASS = data[Enum.PLAYER_DATA.CLASS]
	var secondary: Enum.WEAPON_ID = data[Enum.PLAYER_DATA.SECONDARY_WEAPON]
	var primary: Enum.WEAPON_ID = data[Enum.PLAYER_DATA.PRIMARY_WEAPON]
	var gadget : Enum.GADGET_ID = data[Enum.PLAYER_DATA.GADGET]
	var health: int = classHealth[playerClass]
	
	
	if !Enum.WEAPON_ID.values().has(primary) and !Enum.WEAPON_ID.values().has(secondary) and !Enum.GADGET_ID.values().has(gadget):
		print("Invalid weapon selection")
		_kick_player(senderId)
		return
	
	
	username = check_username(username)
	
	set_player_server_data(senderId, username, Enum.PLAYER_DATA.USERNAME)
	set_player_server_data(senderId, gadget, Enum.PLAYER_DATA.GADGET)
	set_player_server_data(senderId, primary, Enum.PLAYER_DATA.PRIMARY_WEAPON)
	set_player_server_data(senderId, secondary, Enum.PLAYER_DATA.SECONDARY_WEAPON)
	set_player_server_data(senderId, playerClass, Enum.PLAYER_DATA.CLASS)
	set_player_server_data(senderId, health, Enum.PLAYER_DATA.HEALTH)
	
	print(serverStoredPlayerData)
	
	spawnNewPlayer.emit(senderId)
	_push_server_validated_registeration.rpc_id(senderId, primary, health)



@rpc("any_peer", "call_local", "reliable")
func player_reload() -> void:
	var playerId: int = multiplayer.get_remote_sender_id()
	var weaponId: Enum.WEAPON_ID = get_player_weapon(playerId)
	var reloadTime: float = WeaponData.get_weapon_reload_time(weaponId)
	
	
	await get_tree().create_timer(reloadTime - 0.5).timeout


@rpc("authority", "call_local", "reliable")
func _sync_game_data(data : Dictionary[Enum.SERVER_DATA, Variant]) -> void:
	var worldEnvio: int = data[Enum.SERVER_DATA.ENVIROMENT]
	
	Global.changeEnvio.emit(worldEnvio)


@rpc("authority", "call_local", "reliable")
func _push_server_validated_registeration(weapon : Enum.WEAPON_ID, health : int) -> void:
	Global.clientPlayer.weaponManager._equip_new_weapon(weapon)
	Global.clientPlayer.playerHealthManager.health_setup(health)


##Please do not remove this
##Otherwise the server will crash 🥺🥺🥺
@rpc("authority", "call_local", "reliable")
func update_health(newHealth : float) -> void:
	Global.clientPlayer.playerHealthManager.update_health(newHealth)

@rpc("authority", "call_local", "reliable")
func update_list(peerId : int) -> void:
	spawnNewPlayer.emit(peerId)

##Another function you can delete. I dare you 😈
##No issues will arise I promise 🤞
@rpc("authority", "call_local", "reliable")
func apply_recoil(velocity : Vector3) -> void:
	Global.clientPlayer.velocity += velocity
