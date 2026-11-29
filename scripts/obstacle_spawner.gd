class_name ObstacleSpawner
extends Area3D

signal spawn_obstacle()

@onready var obstacle : PackedScene =  preload("res://scenes/obstacle.tscn")
@onready var colliderNode : CollisionShape3D = $CollisionShape3D
@onready var obstaclesNode : Node = $SpawnedObstacles

@export var timeBetweenSpawns : float = 1.0
@export var possibleObstacles : Array[ObstacleDTO]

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
	var randomObstacleIndex : int = randi_range(0, possibleObstacles.size() - 1)
	var obstacleDto = possibleObstacles[randomObstacleIndex]
	var randomPos : Vector3 = get_random_position_in_area(obstacleDto.safeZone)
	var obstacleInstance : Obstacle = obstacle.instantiate()
	obstacleInstance.obstacleDto = obstacleDto
	obstacleInstance.speedMultiplier = speedMultiplier
	obstaclesNode.add_child(obstacleInstance)
	obstacleInstance.global_position = randomPos + global_position
	spawn_obstacle.emit()

func get_random_position_in_area(obstacleSize : float) -> Vector3:
	return Vector3(randf_range(-areaBounds.x + obstacleSize, areaBounds.x - obstacleSize), randf_range(-areaBounds.y + obstacleSize, areaBounds.y - obstacleSize), 0)
