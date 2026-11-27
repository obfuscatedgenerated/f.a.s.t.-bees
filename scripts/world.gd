class_name WorldManager
extends Node3D

@onready var spawnerNode : ObstacleSpawner = $ObstacleSpawner

var timer : float = 0.0
var speedIncreaseConstant : float = 10.0
var frequencyIncreaseConstant : float = 10.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	timer += delta
	var addedSpeedMultiplier = roundf(timer / speedIncreaseConstant)
	var addedFrequencyMultiplier = roundf(timer / frequencyIncreaseConstant)
	spawnerNode.spawnTimerModifier = 1 + addedFrequencyMultiplier
	spawnerNode.speedMultiplier = 1 + addedSpeedMultiplier
