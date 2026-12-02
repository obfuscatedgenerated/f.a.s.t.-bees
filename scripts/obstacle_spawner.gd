class_name ObstacleSpawner
extends Area3D

signal spawn_obstacle()

@onready var obstacle : PackedScene =  preload("res://scenes/obstacle.tscn")
@onready var colliderNode : CollisionShape3D = $CollisionShape3D
@onready var obstaclesNode : Node = $SpawnedObstacles

@export var timeBetweenSpawns : float = 1.0
@export var possibleObstacles : Array[ObstacleDTO]

## Set by the world on ready
@export var swarm : BeeController
## Chance each throw is aimed at the swarm instead of random
@export_range(0.0, 1.0) var aimChance : float = 0.35
## How far an aimed throw can miss the swarm centre by
@export var aimSpread : float = 0.75

var spawnTimer : float = 0.0
var areaBounds : Vector2

var spawnTimerModifier : float = 1.0
var speedMultiplier : float = 1.0

func warm_up_obstacles() -> void:
	var warmUpInstances : Array[Node3D] = []
	for obstacleDto in possibleObstacles:
		var visual : Node3D = obstacleDto.object.instantiate()
		obstaclesNode.add_child(visual)
		visual.global_position = global_position
		warmUpInstances.append(visual)
	await get_tree().process_frame
	await get_tree().process_frame
	for visual in warmUpInstances:
		visual.queue_free()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if (obstacle == null or possibleObstacles.is_empty()):
		print("Obstacles not initialised in spawner correctly")
		return
	areaBounds = Vector2(colliderNode.shape.size.x, colliderNode.shape.size.y) / 2
	
	warm_up_obstacles()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	spawnTimer += delta
	if (spawnTimer >= timeBetweenSpawns / spawnTimerModifier):
		spawn()
		spawnTimer = 0.0

func spawn() -> void:
	if (obstacle == null or possibleObstacles.is_empty()):
		print("Obstacles not initialised in spawner correctly: cannot spawn")
		return
	var obstacleDto : ObstacleDTO = pick_weighted_obstacle()
	var randomPos : Vector3 = get_random_position_in_area(obstacleDto.safeZone)
	var obstacleInstance : Obstacle = obstacle.instantiate()
	obstacleInstance.obstacleDto = obstacleDto
	obstacleInstance.speedMultiplier = speedMultiplier
	obstaclesNode.add_child(obstacleInstance)
	obstacleInstance.global_position = randomPos + global_position
	spawn_obstacle.emit()
func pick_weighted_obstacle() -> ObstacleDTO:
	var totalWeight : float = 0.0
	for obstacleDto in possibleObstacles:
		totalWeight += maxf(obstacleDto.spawnWeight, 0.0)
	if totalWeight <= 0.0:
		return possibleObstacles.pick_random()

	var roll : float = randf() * totalWeight
	for obstacleDto in possibleObstacles:
		roll -= maxf(obstacleDto.spawnWeight, 0.0)
		if roll < 0.0:
			return obstacleDto
	return possibleObstacles.back()

func get_random_position_in_area(obstacleSize : float) -> Vector3:
	if swarm != null and randf() < aimChance:
		return get_aimed_position(obstacleSize)
	return Vector3(randf_range(-areaBounds.x + obstacleSize, areaBounds.x - obstacleSize), randf_range(-areaBounds.y + obstacleSize, areaBounds.y - obstacleSize), 0)

# andrei lobs it at the swarm, so camping anywhere (walls included) gets punished
func get_aimed_position(obstacleSize : float) -> Vector3:
	var swarmOffset : Vector3 = swarm.get_swarm_centre() - global_position
	var jitter : Vector2 = Vector2.from_angle(randf() * TAU) * randf() * aimSpread
	var maxX : float = maxf(areaBounds.x - obstacleSize, 0.0)
	var maxY : float = maxf(areaBounds.y - obstacleSize, 0.0)
	return Vector3(
		clampf(swarmOffset.x + jitter.x, -maxX, maxX),
		clampf(swarmOffset.y + jitter.y, -maxY, maxY),
		0
	)
