class_name Bee
extends CharacterBody3D

signal killBee(beeID)

var beeID : int
var dead : bool = false

@export_group("Wall Bounce")
## Speed a bee is flung away from a wall with, regardless of how gently it touched it
@export var wall_bounce_speed : float = 6.0
## How much of the bee's sideways speed (along the wall) survives the bounce
@export_range(0.0, 1.0) var wall_slide_keep : float = 0.6

@export_group("Wall Feedback")
@export var flash_colour : Color = Color(1.0, 1.0, 1.0)
@export var flash_time : float = 0.12
@export var hit_squash : float = 1.6

@onready var sprite : AnimatedSprite3D = $BeeSprite
@onready var base_colour : Color = sprite.modulate
@onready var base_sprite_scale : Vector3 = sprite.scale

var touching_wall_last_frame : bool = false
var flash_timer : float = 0.0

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
	var touching_wall := false
	var wall_normal := Vector3.ZERO
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider = collision.get_collider()
		if collider is Obstacle:
			die()
			return
		if coll_ids.has(collider.name):
			touching_wall = true
			wall_normal += collision.get_normal()

	if touching_wall:
		wall_normal = wall_normal.normalized()
		# keep some of the motion along the wall, replace the motion into it with a hard fling away
		var along_wall := newVelocity - wall_normal * newVelocity.dot(wall_normal)
		velocity = along_wall * wall_slide_keep + wall_normal * wall_bounce_speed

	# only react on the moment of impact, not every frame spent in contact
	if touching_wall and not touching_wall_last_frame:
		_wall_hit()
	touching_wall_last_frame = touching_wall

	_update_flash(get_physics_process_delta_time())


func _wall_hit() -> void:
	flash_timer = flash_time
	var squash_tween := create_tween()
	squash_tween.tween_property(sprite, "scale", base_sprite_scale * hit_squash, flash_time * 0.5)
	squash_tween.tween_property(sprite, "scale", base_sprite_scale, flash_time * 1.5)


func _update_flash(delta: float) -> void:
	if flash_timer <= 0.0:
		return
	flash_timer -= delta
	sprite.modulate = flash_colour if flash_timer > 0.0 else base_colour
