class_name Obstacle
extends CharacterBody3D

@export var obstacleDto : ObstacleDTO

@onready var objectNode : Node3D = $Object

var speedMultiplier : float = 1.0
var randRotDeg : Vector3
var child : Node3D
var collisionShapes : Array[CollisionShape3D] = []


func bake_faces(faces: PackedVector3Array, bakeTransform: Transform3D) -> PackedVector3Array:
	var bakedFaces := PackedVector3Array()
	bakedFaces.resize(faces.size())
	for index in faces.size():
		bakedFaces[index] = bakeTransform * faces[index]
	return bakedFaces


func create_trimesh_from_node(root: Node3D) -> void:
	var meshInstances : Array[Node] = root.find_children("*", "MeshInstance3D", true, false)
	if root is MeshInstance3D:
		meshInstances.append(root)

	var objectSpaceInverse : Transform3D = objectNode.global_transform.affine_inverse()

	for meshInstance in meshInstances:
		if meshInstance.mesh == null:
			continue

		# mesh transform relative to objectNode (includes objectScale + objectBaseRotDeg)
		var relativeTransform : Transform3D = objectSpaceInverse * meshInstance.global_transform

		var shape := ConcavePolygonShape3D.new()
		shape.set_faces(bake_faces(meshInstance.mesh.get_faces(), relativeTransform))

		var collisionShape := CollisionShape3D.new()
		collisionShape.shape = shape
		collisionShape.transform = objectNode.transform
		add_child(collisionShape)
		collisionShapes.append(collisionShape)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if obstacleDto == null:
		print("Obstacle not assigned DTO")
		return

	child = obstacleDto.object.instantiate()
	child.scale = obstacleDto.objectScale
	child.rotation_degrees = obstacleDto.objectBaseRotDeg
	objectNode.add_child(child)

	create_trimesh_from_node(child)

	# choose random rotation speed
	randRotDeg = Vector3(
		randf_range(obstacleDto.objectRandRotDegMinSpeed.x, obstacleDto.objectRandRotDegMaxSpeed.x),
		randf_range(obstacleDto.objectRandRotDegMinSpeed.y, obstacleDto.objectRandRotDegMaxSpeed.y),
		randf_range(obstacleDto.objectRandRotDegMinSpeed.z, obstacleDto.objectRandRotDegMaxSpeed.z)
	)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	# spin visual + colliders together in physics step so they stay in sync
	objectNode.rotation_degrees += randRotDeg * delta
	for collisionShape in collisionShapes:
		collisionShape.transform = objectNode.transform

	velocity = Vector3(0.0, 0.0, -obstacleDto.speed) * speedMultiplier * delta
	move_and_slide()

	for collisionIndex in get_slide_collision_count():
		var collision = get_slide_collision(collisionIndex)
		var otherBody = collision.get_collider()

		if otherBody is Bee:
			otherBody.die()


func _on_area_entered(area: Area3D) -> void:
	if area is ObstacleDespawner:
		print("Despawning Obstacle")
		queue_free()


func _on_body_entered(body: Node3D) -> void:
	if body is Bee:
		print("Killing Bee")
		body.die()
