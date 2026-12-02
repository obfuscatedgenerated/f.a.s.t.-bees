class_name BeeController
extends Node3D

signal beeDied(aliveBeeCount)
signal gameOver

@export var camera: Camera3D
@export var bee_scene: PackedScene

@export var z_plane: float = -35.0
@export_range(1, 200) var max_bee_count: int = 50

@export var swarm_radius: float = 0.4
@export var wander_change_time: float = 0.5
@export var separation_radius: float = 0.3
@export var separation_strength: float = 0.3

@export var base_speed: float = 4
@export var cursor_speed_boost: float = 8
@export var max_speed: float = 12.0
@export var acceleration: float = 8.0
@export var swarm_max_db: float = -6.0

## How much faster bees can change velocity when moving away from their spot (stops them swinging past the mouse)
@export var braking_multiplier: float = 1.25

@onready var sound_origin = $SoundOrigin
@onready var small_swarm_audio: AudioStreamPlayer3D = $SoundOrigin/SmallSwarm
@onready var large_swarm_audio: AudioStreamPlayer3D = $SoundOrigin/LargeSwarm
@onready var death_audio: AudioStreamPlayer3D = $SoundOrigin/Death

var bees: Array[Bee] = []
var aliveBeeCount : int
var velocities: Array[Vector3] = []
var wander_offsets: Array[Vector3] = []
var wander_timers: Array[float] = []
var mouse_world_position = Vector3.ZERO
var previous_mouse_world_position = Vector3.ZERO
var mouse_world_speed = 0.0

func _ready() -> void:
	mouse_world_position = _get_mouse_world_position()
	previous_mouse_world_position = mouse_world_position
	aliveBeeCount = max_bee_count

	for i in range(max_bee_count):
		#instantiate new bees
		var new_bee = bee_scene.instantiate() as Bee
		new_bee.beeID = i
		new_bee.killBee.connect(_bee_hit)
		add_child(new_bee)
		
		#set them within an area around the center
		new_bee.global_position = Vector3(global_position.x, global_position.y, z_plane) + _random_disk_offset(swarm_radius)
		
		#stor in array to be referenced later
		bees.append(new_bee)
		velocities.append(Vector3.ZERO)
		wander_offsets.append(_random_disk_offset(swarm_radius))
		wander_timers.append(randf_range(0.0, wander_change_time))
	
	_update_swarm_audio()


func get_swarm_centre() -> Vector3:
	var position_sum := Vector3.ZERO
	var alive_count := 0
	for bee in bees:
		if bee == null:
			continue
		position_sum += bee.global_position
		alive_count += 1
	if alive_count == 0:
		return global_position
	return position_sum / alive_count

func _update_sound_origin() -> void:
	sound_origin.global_position = get_swarm_centre()

func _update_swarm_audio() -> void:
	var swarm_fraction := clampf(float(aliveBeeCount) / float(max_bee_count), 0.0, 1.0)
	var small_volume := lerpf(1.0, 0.6, swarm_fraction) if aliveBeeCount > 0 else 0.0
	var large_volume := swarm_fraction
	var volume_tween := create_tween().set_parallel(true)
	volume_tween.tween_property(small_swarm_audio, "volume_db", _linear_to_safe_db(small_volume), 0.3)
	volume_tween.tween_property(large_swarm_audio, "volume_db", _linear_to_safe_db(large_volume), 0.3)

func _linear_to_safe_db(linear_volume: float) -> float:
	return maxf(linear_to_db(linear_volume) + swarm_max_db, -80.0)

func _physics_process(delta: float) -> void:
	var new_mouseposition = _get_mouse_world_position()
	mouse_world_speed = new_mouseposition.distance_to(previous_mouse_world_position) / delta
	previous_mouse_world_position = new_mouseposition
	mouse_world_position = new_mouseposition

	#scale max speed based on distance mouse has travelled since last frame
	var target_speed = minf(
		base_speed + (mouse_world_speed * cursor_speed_boost),
		max_speed
	)

	#give all bees somewhere to buzz off to hwne timer runs out
	for i in range(bees.size()):
		wander_timers[i] -= delta
		if wander_timers[i] <= 0.0:
			wander_offsets[i] = _random_disk_offset(swarm_radius)
			wander_timers[i] = randf_range(
				wander_change_time * 0.5,
				wander_change_time * 1.5
			)

	#cycle through all bees and buzz them off to previously identified buzz off positions
	for i in range(bees.size()):
		var bee = bees[i]
		
		if (bee == null):
			continue

		var new_buzz_spot = mouse_world_position + wander_offsets[i]
		var new_buzz_direction_v = new_buzz_spot - bee.global_position

		var max_buzz_speed = Vector3.ZERO
		if new_buzz_direction_v.length() > 0.01:
			max_buzz_speed = new_buzz_direction_v.normalized() * target_speed

		var separation = _get_separation(i)
		max_buzz_speed += separation * separation_strength

		# moving away from where it wants to go means it overshot, so brake harder
		var bee_acceleration = acceleration
		if velocities[i].dot(max_buzz_speed) < 0.0:
			bee_acceleration *= braking_multiplier
		velocities[i] = velocities[i].move_toward(
			max_buzz_speed,
			bee_acceleration * delta
		)

		bee.moveBee(velocities[i])
		velocities[i] = bee.velocity
		
	_update_sound_origin()

func _get_mouse_world_position() -> Vector3:
	var mouse_position = get_viewport().get_mouse_position()
	var ray_origin = camera.project_ray_origin(mouse_position)
	var ray_direction = camera.project_ray_normal(mouse_position)
	var distance = (z_plane - ray_origin.z) / ray_direction.z
	var spot = ray_origin + ray_direction * distance
	spot.z = z_plane
	return spot


func _get_separation(bee_index: int) -> Vector3:
	#get bee position and check it against other bees position
	var separation = Vector3.ZERO
	var bee_position = bees[bee_index].global_position

	for other_index in range(bees.size()):
		#if is same bee nuh uh!!! buzz off!!!!!!
		if other_index == bee_index:
			continue
			
		if (bees[other_index] == null):
			continue

		var offset = bee_position - bees[other_index].global_position
		var distance = offset.length()

		if distance < separation_radius:
			separation += offset.normalized() * (1.0 - distance / separation_radius)

	return separation


func _random_disk_offset(radius: float) -> Vector3:
	var angle = randf() * TAU
	var distance = sqrt(randf()) * radius
	return Vector3(cos(angle) * distance, sin(angle) * distance, 0.0)
	
func _bee_hit(beeID : int) -> void:
	if (beeID >= bees.size() or beeID < 0):
		print("Bee ID out of range")
		return
	var hitBee : Bee = bees[beeID]
	hitBee.killBee.disconnect(_bee_hit)
	hitBee.queue_free()
	bees[beeID] = null
	aliveBeeCount -= 1
	death_audio.play()
	_update_swarm_audio()
	beeDied.emit(aliveBeeCount)
	print("GoodBee")
	if (aliveBeeCount <= 0):
		gameOver.emit()
