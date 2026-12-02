class_name ObstacleDTO
extends Resource

@export var object : PackedScene
@export var objectScale: Vector3 = Vector3(1.0, 1.0, 1.0)
@export var objectBaseRotDeg : Vector3 = Vector3(0.0, 0.0, 0.0)
@export var objectRandRotDegMinSpeed : Vector3 = Vector3(0.0, 0.0, 0.0)
@export var objectRandRotDegMaxSpeed : Vector3 = Vector3(0.0, 0.0, 0.0)
@export var speed : float
@export var safeZone: float
## Relative chance of being picked when spawning (2.0 = twice as likely as 1.0)
@export var spawnWeight: float = 1.0
