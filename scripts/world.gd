class_name WorldManager
extends Node3D

@onready var spawnerNode : ObstacleSpawner = $ObstacleSpawner

@export var maxSpeedMultiplier : float = 10.0
@export var maxSpawnFrequencyMultiplier : float = 10.0

var timer : float = 0.0
var speedIncreaseConstant : float = 10.0
var frequencyIncreaseConstant : float = 10.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	timer += delta
	var newSpeedMultiplier = 1 + (timer / speedIncreaseConstant)
	var newFrequencyMultiplier = 1 + (timer / frequencyIncreaseConstant)
	if (newSpeedMultiplier < maxSpeedMultiplier):
		spawnerNode.speedMultiplier = newSpeedMultiplier
	if (newFrequencyMultiplier < maxSpawnFrequencyMultiplier):
		spawnerNode.spawnTimerModifier = 1 + newFrequencyMultiplier
