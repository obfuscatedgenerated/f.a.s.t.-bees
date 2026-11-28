class_name ObstacleDespawner
extends Area3D

func _on_body_entered(body: Node3D) -> void:
	print("Test")
	if (body is Obstacle):
		print("Despawning Obstacle")
		body.queue_free()
