class_name WorldManager
extends Node3D

@onready var spawnerNode : ObstacleSpawner = $ObstacleSpawner
@onready var gameUINode : UIViewModel = $"CanvasLayer/Game HUD"
@onready var beeControlNode : BeeController = $"BeeController"

@export var maxSpeedMultiplier : float = 10.0
@export var maxSpawnFrequencyMultiplier : float = 10.0
@export var timeToWin : float

var elapsedTime : float = 0.0
var speedIncreaseConstant : float = 10.0
var frequencyIncreaseConstant : float = 10.0
var aliveBees : int

@onready var scrolling_y : Array[MeshInstance3D] = [$Corridor/Floor/Mesh, $Corridor/Cieling/Mesh]
@onready var scrolling_x_pos : Array[MeshInstance3D] = [$"Corridor/L Wall/Mesh", $"Corridor/L Wall/ScurtingMesh"]
@onready var scrolling_x_min : Array[MeshInstance3D] = [$"Corridor/R Wall/Mesh", $"Corridor/R Wall/ScurtingMesh"]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	gameUINode.setBeesRemaining(beeControlNode.max_bee_count)
	gameUINode.setTimer(0.0)
	gameUINode.setMaxTime(timeToWin)
	aliveBees = beeControlNode.max_bee_count


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	elapsedTime += delta
	gameUINode.setTimer(elapsedTime)
	if (elapsedTime >= timeToWin):
		gameWin()
	var newSpeedMultiplier = 1 + (elapsedTime / speedIncreaseConstant)
	var newFrequencyMultiplier = 1 + (elapsedTime / frequencyIncreaseConstant)
	if (newSpeedMultiplier < maxSpeedMultiplier):
		spawnerNode.speedMultiplier = newSpeedMultiplier
	if (newFrequencyMultiplier < maxSpawnFrequencyMultiplier):
		spawnerNode.spawnTimerModifier = 1 + newFrequencyMultiplier
	
	for idx in scrolling_x_pos.size():
		var entry = scrolling_x_pos[idx]
		entry.get_active_material(0).uv1_offset.x += delta
	
	for idx in scrolling_x_min.size():
		var entry = scrolling_x_min[idx]
		entry.get_active_material(0).uv1_offset.x -= delta
	
	for idx in scrolling_y.size():
		var entry = scrolling_y[idx]
		entry.get_active_material(0).uv1_offset.y -= delta


func _on_bee_controller_bee_died(aliveBeeCount) -> void:
	gameUINode.setBeesRemaining(aliveBeeCount)
	aliveBees = aliveBeeCount

func gameWin():
	print(aliveBees)
	var sceneInstance : WinScreen = preload("res://scenes/game_win.tscn").instantiate() 
	get_tree().root.add_child(sceneInstance)
	sceneInstance.setBees(aliveBees)
	queue_free()

func gameOver() -> void:
	var sceneInstance = preload("res://scenes/game_over.tscn").instantiate() 
	get_tree().root.add_child(sceneInstance)
	queue_free()
