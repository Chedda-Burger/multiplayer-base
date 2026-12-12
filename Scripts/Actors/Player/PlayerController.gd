class_name Player extends CharacterBase 

@onready var ui: PlayerUi

@onready var inputHandler: PlayerInputHandler = $InputHandler
@onready var movementController: PlayerMovementController = $PlayerMovementController
@onready var visionManager: VisionManager = $VisionManager
@onready var weaponManager: WeaponManager = $WeaponManager
@onready var playerHealthManager: PlayerHealthManager = $PlayerHealthManager
@onready var playerAnimHandler: PlayerAnimationHandler = $PlayerAnimHandler
@onready var animationPlayer: AnimationPlayer = $AnimationPlayer
@onready var animationTree: AnimationTree = $AnimationTree


func _ready() -> void:
	if !is_multiplayer_authority(): return
	Global.clientPlayer = self
	_instantiate_UI()
	
	playerHealthManager.setup()
	
	weaponManager._equip_new_weapon(Enum.WEAPON_ID.AK_47)
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if !is_multiplayer_authority(): return
	
	inputHandler.tick()
	weaponManager.tick()
	
	
	if Global.commandPanelActive: return
	
	
	movementController.tick(delta)
	
	ui.tick()
	playerAnimHandler.tick()

func _instantiate_UI() -> void:
	var uiScene = preload("res://Scenes/2D/Player/PlayerUi.tscn")
	ui = uiScene.instantiate()
	ui.set_multiplayer_authority(get_multiplayer_authority())
	ui.localPlayer = self
	$PlayerUI.add_child(ui)
