extends Node2D

@export var delay = 0.5
@export var speed = 10
@export var startBeeCount = 20
var mouseposition
var rng = RandomNumberGenerator.new()
var screenSize
var beeTexture = load("res://assets/sprites/bee-placeholder.png")
var beeScene = preload("res://scenes/bee.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screenSize = get_viewport_rect().size
	position = Vector2(screenSize.x / 2, screenSize.y / 2)
	
	var newBee = beeScene.instantiate()
	add_child(newBee)
	
	## instantiate bee sprites
	#for n in range(startBeeCount):
		##print(screenSize.x, screenSize.y)
		#var spawnPointX = rng.randf_range(0, screenSize.x)
		#var spawnPointY = rng.randf_range(0, screenSize.y)
		#
		#var new_bee = Sprite2D.new()
		#new_bee.texture = beeTexture
		#
		## set location to random within circle around mouse
		#new_bee.global_position = Vector2(spawnPointX, spawnPointY)
		#new_bee.scale = Vector2(0.1, 0.1)
		##add_child(new_bee)
		##add_to_group('bees', new_bee)
		##add_sibling(new_bee)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	mouseposition = get_local_mouse_position()
	position += mouseposition
