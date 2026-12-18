class_name PlayerUi extends Control

var localPlayer: Player

@onready var positionLabel: Label = $DebugUI/RightVBoxContainer/Position
@onready var ammoLabel: Label = $DebugUI/RightVBoxContainer/Ammo

@onready var fpsLabel: Label = $DebugUI/LeftVBoxContainer/FPS
@onready var idLabel: Label = $DebugUI/LeftVBoxContainer/Id
@onready var weaponLabel: Label = $DebugUI/LeftVBoxContainer/Weapon


@onready var healthBar: ColorRect = $GameUi/Health/HealthBar
@onready var healthBarLabel: Label = $GameUi/Health/HealthBarText

func _ready() -> void:
	idLabel.text = str(multiplayer.get_unique_id())

func tick() -> void:
	update_hud()
	

func update_hud() -> void:
	update_ammo()
	update_fps()
	update_position()

func update_ammo() -> void:
	ammoLabel.text = str(localPlayer.weaponManager.loadedCount)

func update_position() -> void:
	var pos : Vector3 = localPlayer.position
	
	positionLabel.text = str(
	"x: ", "%0.2f" % pos.x, 
	"  y: ", "%0.2f" % pos.y, 
	"  z: ", "%0.2f" % pos.z )

func update_fps() -> void:
	fpsLabel.text = str(Engine.get_frames_per_second())

func update_healthbar(newHealth : float, maxHealth : int) -> void:
	var healthPercentage: float = (newHealth / maxHealth)
	var healthBarText: String = str(int(newHealth), "/", maxHealth)
	
	healthBar.material.set_shader_parameter("value", healthPercentage)
	healthBarLabel.text = healthBarText

func update_segment_count(newCount : int) -> void:
	healthBar.material.set_shader_parameter("count", newCount)


func hit_confirm() -> void:
	pass

func update_equipped_weapon(newWeapon : String) -> void:
	weaponLabel.text = newWeapon
