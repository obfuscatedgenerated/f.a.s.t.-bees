class_name ObstacleDTO
extends Resource

@export var object : PackedScene
@export var objectScale: Vector3 = Vector3(1.0, 1.0, 1.0)
@export var objectBaseRotDeg : Vector3 = Vector3(0.0, 0.0, 0.0)
@export var objectRandRotDegMinSpeed : Vector3 = Vector3(0.0, 0.0, 0.0)
@export var objectRandRotDegMaxSpeed : Vector3 = Vector3(0.0, 0.0, 0.0)
@export var colliderSize : float
@export var speed : float

# TODO accept custom collider shape, cans are vertical, stools are funny!
# TODO make the collider rotate with the objectRot
# TODO randomiser weighting
# TODO make the fact that scale is only the mesh not collider clearer
# TODO adapt speed as game goes
