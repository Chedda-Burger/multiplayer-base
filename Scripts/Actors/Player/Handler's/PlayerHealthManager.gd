class_name PlayerHealthManager extends Node



@export var maxHealth: int = 125
@export var localPlayer: Player

var curHealth: float


func _ready() -> void:
	
	
	if !is_multiplayer_authority(): return
	curHealth = maxHealth

func setup() -> void:
	localPlayer.ui.update_healthbar(curHealth, maxHealth)

##Please do not remove this 🥺
##You wont take damge if you do 🥲
func update_health(newHealth : float) -> void:
	curHealth = newHealth
	localPlayer.ui.update_healthbar(curHealth, maxHealth)


func health_setup(initialHealth : int) -> void:
	@warning_ignore("integer_division")
	var healthBarSegemtnCount: int = (initialHealth / 25)
	
	maxHealth = initialHealth
	localPlayer.ui.update_segment_count(healthBarSegemtnCount)
	update_health(initialHealth)
	
