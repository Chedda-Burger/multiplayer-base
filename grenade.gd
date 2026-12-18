extends RigidBody3D

@export_range(0.0, 10, 0.5) var explosionTime: float
@export var maxKnockbackStrength: float = 12
@export var minKnockbackStrength: float = 3


@onready var explosionArea: Area3D = $Area3D
@onready var particleEmitter: GPUParticles3D = $GPUParticles3D
@onready var timer: Timer = $Timer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !multiplayer.is_server(): return
	
	timer.start(explosionTime)
	timer.timeout.connect(explode)


func explode() -> void:
	var explodedEntities: Array[Node3D] = explosionArea.get_overlapping_bodies()
	particleEmitter.emitting = true
	
	for obj in explodedEntities:
		if obj is Player:
			var results: Dictionary = _perform_hitscan_check(obj)
			
			if results.is_empty(): return
			
			var collider: Node3D = results.get("collider")
			var hitPosition: Vector3 = results.get("position")
			var hitNormal: Vector3 = results.get("normal")
			var hitObjectPath: NodePath = collider.get_path()
			
			Global.gameController.request_bullet_decal_spawn.rpc(hitPosition, hitNormal, hitObjectPath)
			
			_apply_recoil(collider)

func _physics_process(_delta: float) -> void:
	$Label3D.text = str(timer.time_left)

func _perform_hitscan_check(targetObj : Player) -> Dictionary:
	var to: Vector3 = targetObj.global_position + Vector3.UP
	var from: Vector3 = global_position
	var collisionLayers: int = 1 | 2 
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, collisionLayers)
	var spaceState: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var results: Dictionary = spaceState.intersect_ray(query)
	
	return results

func _apply_recoil(object : Player) -> void:
	var playerId: int = int(object.name)
	var targetPos: Vector3 = object.global_position
	var knckbackDir: Vector3 = (targetPos - global_position).normalized()
	var distance: float = global_position.distance_to(targetPos)

	var strength: float = clampf(1.0 - (distance / 1000), 0.0, 1.0)
	var knockbackStrength: float = lerpf(minKnockbackStrength, maxKnockbackStrength, strength)
	
	knckbackDir.y += 0.35
	knckbackDir.normalized()
	
	var newVel: Vector3 = knckbackDir * knockbackStrength
	MultiplayerManager.apply_recoil.rpc_id(playerId, newVel)
