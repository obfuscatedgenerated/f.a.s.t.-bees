class_name Bee
extends CharacterBody3D

signal killBee(beeID)

var beeID : int

func die():
	print("ow")
	killBee.emit(beeID)


func moveBee(newVelocity: Vector3) -> void:
	velocity = newVelocity
	move_and_slide()
