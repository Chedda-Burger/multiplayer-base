@tool
extends WorldEnvironment

var loadedWorldEnvios: Dictionary[Enum.WORLD_ENVIO, Environment] = {
	Enum.WORLD_ENVIO.MORNING : preload("uid://lmn1xhxlak3g"),
	Enum.WORLD_ENVIO.DAY : preload("uid://btx2w8nu6etc8"),
	Enum.WORLD_ENVIO.NIGHT : preload("uid://kfidut20c74r"),
	Enum.WORLD_ENVIO.SPACE : preload("uid://bmicaqfrilceo"),
	Enum.WORLD_ENVIO.ALIEN : preload("uid://diwnbi45nw36r"),
}


@export var activeSkyBox: Enum.WORLD_ENVIO = Enum.WORLD_ENVIO.NIGHT:
	set(value):
		editor_rotate(value)


func _ready() -> void:
	environment = loadedWorldEnvios[activeSkyBox]
	

func editor_rotate(envio) -> void:
	if loadedWorldEnvios[envio] != null:
		environment = loadedWorldEnvios[envio]
	
