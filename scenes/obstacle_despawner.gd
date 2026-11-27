class_name ObstacleDespawner
extends Area3D

func _on_body_entered(body: Node3D) -> void:
	print(body.get_class())
	print(str(Obstacle))
	if (body.get_class() == str(Obstacle)):
		print("Despawning Obstacle")
		body.queue_free()
