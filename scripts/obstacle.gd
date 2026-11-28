class_name  Obstacle
extends CharacterBody3D

@export var obstacleDto : ObstacleDTO

@onready var objectNode : Node3D = $Object
@onready var collisionNode : CollisionShape3D = $CollisionShape3D

var speedMultiplier : float = 1.0
var randRotDeg : Vector3
var child : Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if (obstacleDto == null):
		print("Obstacle not assigned DTO")
		pass
		
	child = obstacleDto.object.instantiate()
	child.scale = obstacleDto.objectScale
	child.rotation_degrees = obstacleDto.objectBaseRotDeg
	objectNode.add_child(child)
	
	collisionNode.shape = collisionNode.shape.duplicate()
	collisionNode.shape.radius = obstacleDto.colliderSize
	
	# choose random rotation speed
	randRotDeg = Vector3(
		randf_range(obstacleDto.objectRandRotDegMinSpeed.x, obstacleDto.objectRandRotDegMaxSpeed.x),
		randf_range(obstacleDto.objectRandRotDegMinSpeed.y, obstacleDto.objectRandRotDegMaxSpeed.y),
		randf_range(obstacleDto.objectRandRotDegMinSpeed.z, obstacleDto.objectRandRotDegMaxSpeed.z)
	)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	velocity = Vector3(0.0, 0.0, -obstacleDto.speed) * speedMultiplier * delta
	# print("My speed is: %s" % velocity.z)
	move_and_slide()
	
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var otherBody = collision.get_collider()
		
		if (otherBody is Bee):
			otherBody.die()

func _process(delta: float) -> void:
	objectNode.rotation_degrees += randRotDeg * delta


func _on_area_entered(area: Area3D) -> void:
	if (area is ObstacleDespawner):
		print("Despawning Obstacle")
		queue_free()


func _on_body_entered(body: Node3D) -> void:
	if (body is Bee):
		print("Killing Bee")
		body.die()
