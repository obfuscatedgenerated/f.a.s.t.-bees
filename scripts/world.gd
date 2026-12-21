class_name WorldManager
extends Node3D

@onready var spawnerNode : ObstacleSpawner = $Andrei/ObstacleSpawner
@onready var gameUINode : UIViewModel = $"CanvasLayer/Game HUD"
@onready var beeControlNode : BeeController = $"BeeController"

@export var maxSpeedMultiplier : float = 10.0
@export var maxSpawnFrequencyMultiplier : float = 10.0
@export var timeToWin : float

@export_group("Aimed Throws")
## Chance a throw is aimed at the swarm at the start of a run
@export_range(0.0, 1.0) var aimChanceStart : float = 0.05
## Chance the curve approaches but never reaches, so it stays fair in endless too
@export_range(0.0, 1.0) var aimChanceMax : float = 0.35
## Seconds to close ~63% of the gap between start and max
@export var aimChanceTimeConstant : float = 30.0

@export_group("Endless Chase")
## Seconds for Andrei to close ~63% of the remaining gap to andreiEndDistance in endless
@export var endlessChaseTimeConstant : float = 120.0

var andreiStartZ : float

var zPos : float = 0.0
var elapsedTime : float = 0.0

## Seconds for obstacle speed to go up by 1x (note that the spawner gets closer via the andrei tween too!)
@export var speedIncreaseConstant : float = 120.0
## How far from the swarm Andrei stops at the end of the round (obstacles spawn from him, so this sets the final reaction time)
@export var andreiEndDistance : float = 25.0
## Seconds for spawn rate to go up by 1x
@export var frequencyIncreaseConstant : float = 20.0
var aliveBees : int

@onready var scrolling_y : Array[MeshInstance3D] = [$Corridor/Floor/Mesh, $Corridor/Cieling/Mesh]
@onready var scrolling_x_pos : Array[MeshInstance3D] = [$"Corridor/L Wall/Mesh", $"Corridor/L Wall/ScurtingMesh"]
@onready var scrolling_x_min : Array[MeshInstance3D] = [$"Corridor/R Wall/Mesh", $"Corridor/R Wall/ScurtingMesh"]

var oxr := XRServer.find_interface("OpenXR")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if oxr and oxr.is_initialized():
		var vr_rig: XROrigin3D = preload("res://scenes/vr_rig.tscn").instantiate()
		add_child(vr_rig)
		vr_rig.global_transform = $Camera3D.global_transform
		vr_rig.global_position.z += 8
		vr_rig.global_position.y = 0
		vr_rig.get_node("Camera").make_current()
		get_viewport().use_xr = true
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	
	spawnerNode.swarm = beeControlNode
	gameUINode.setBeesRemaining(beeControlNode.max_bee_count)
	gameUINode.setTimer(0.0)
	gameUINode.setMaxTime(timeToWin)
	aliveBees = beeControlNode.max_bee_count
	zPos = beeControlNode.z_plane
	
	andreiStartZ = $Andrei.global_position.z
	if not GameSession.endless:
		var andreiTween = get_tree().create_tween()
		andreiTween.tween_property($Andrei, "global_position", Vector3(0, 5, zPos + andreiEndDistance), timeToWin)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	elapsedTime += delta
	gameUINode.setTimer(elapsedTime)
	if not GameSession.endless and elapsedTime >= timeToWin:
		gameWin()
	var newSpeedMultiplier = 1 + (elapsedTime / speedIncreaseConstant)
	var newFrequencyMultiplier = 1 + (elapsedTime / frequencyIncreaseConstant)
	if (newSpeedMultiplier < maxSpeedMultiplier):
		spawnerNode.speedMultiplier = newSpeedMultiplier
	if (newFrequencyMultiplier < maxSpawnFrequencyMultiplier):
		spawnerNode.spawnTimerModifier = 1 + newFrequencyMultiplier
	spawnerNode.aimChance = aimChanceMax - (aimChanceMax - aimChanceStart) * exp(-elapsedTime / aimChanceTimeConstant)
	
	for idx in scrolling_x_pos.size():
		var entry = scrolling_x_pos[idx]
		entry.get_active_material(0).uv1_offset.x += delta
	
	for idx in scrolling_x_min.size():
		var entry = scrolling_x_min[idx]
		entry.get_active_material(0).uv1_offset.x -= delta
	
	for idx in scrolling_y.size():
		var entry = scrolling_y[idx]
		entry.get_active_material(0).uv1_offset.y -= delta
	
	if GameSession.endless:
		# andrei creeps towards andreiEndDistance but never reaches it
		var minZ : float = zPos + andreiEndDistance
		$Andrei.global_position.z = minZ + (andreiStartZ - minZ) * exp(-elapsedTime / endlessChaseTimeConstant)

		# award points based on difficulty and fraction of bees alive
		var startDistance : float = andreiStartZ - zPos
		var currentDistance : float = $Andrei.global_position.z - zPos
		var difficulty : float = spawnerNode.speedMultiplier * (startDistance / currentDistance)
		var swarmFraction : float = float(aliveBees) / float(beeControlNode.max_bee_count)
		gameUINode.addScore(100.0 * difficulty * (0.5 + 0.5 * swarmFraction) * delta)


func _on_bee_controller_bee_died(aliveBeeCount) -> void:
	gameUINode.setBeesRemaining(aliveBeeCount)
	aliveBees = aliveBeeCount

func gameWin():
	print(aliveBees)
	if not SaveData.is_endless_unlocked():
		GameSession.just_unlocked_endless = true
	SaveData.unlock_endless()
	var sceneInstance : EndScreen = preload("res://scenes/game_win.tscn").instantiate() 
	get_tree().root.add_child(sceneInstance)
	queue_free()

func gameOver() -> void:
	if GameSession.endless:
		GameSession.endless_score = int(gameUINode.score)
		GameSession.endless_score_fmt = gameUINode.format_with_commas(int(gameUINode.score))
		GameSession.endless_time = elapsedTime
	
	var sceneInstance : EndScreen= preload("res://scenes/game_over.tscn").instantiate() 
	get_tree().root.add_child(sceneInstance)
	queue_free()
