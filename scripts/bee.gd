class_name Bee
extends CharacterBody3D

signal killBee(beeID)

var beeID : int
var dead : bool = false

@export_range(0.0, 1.0) var bounce_dampening = 0.9

func die():
	if dead:
		return
	dead = true
	print("ow")
	killBee.emit(beeID)


func moveBee(newVelocity: Vector3) -> void:
	newVelocity.z = 0
	velocity = newVelocity
	move_and_slide()
	
	var coll_ids = ["R Wall", "L Wall", "Floor", "Cieling"] #who spelt this wrong, numpty
	var bounced_velocity := newVelocity
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider = collision.get_collider()
		if collider is Obstacle:
			die()
			return
		var name = collider.name
		if coll_ids.has(name):
			var normal := collision.get_normal()
			if bounced_velocity.dot(normal) < 0.0:
				bounced_velocity = bounced_velocity.bounce(normal)
			velocity = bounced_velocity * bounce_dampening
