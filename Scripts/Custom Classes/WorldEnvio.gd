@tool
class_name GameWorldEnvionment extends WorldEnvironment

var loadedWorldEnvios: Dictionary[Enum.WORLD_ENVIO, Environment] = {
	Enum.WORLD_ENVIO.MORNING : preload("uid://lmn1xhxlak3g"),
	Enum.WORLD_ENVIO.DAY : preload("uid://btx2w8nu6etc8"),
	Enum.WORLD_ENVIO.NIGHT : preload("uid://kfidut20c74r"),
	Enum.WORLD_ENVIO.SPACE : preload("uid://bmicaqfrilceo"),
	Enum.WORLD_ENVIO.ALIEN : preload("uid://diwnbi45nw36r"),
}


@export var activeSkyBox: Enum.WORLD_ENVIO:
	set(value):
		_change_enviroment(value)
		activeSkyBox = value


func _ready() -> void:
	Global.changeEnvio.connect(_change_enviroment)

func _change_enviroment(envio : Enum.WORLD_ENVIO) -> void:
	environment = loadedWorldEnvios[envio]
