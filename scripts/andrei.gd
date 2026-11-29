class_name Andrei
extends Node3D

@onready var torsoSprite : Sprite3D = $Torso
@onready var throwTimer : Timer = $ThrowDuration

@export var torsoSpriteTexture : Texture2D
@export var torsoThrowTexture : Texture2D
@export var throwDuration : float = 0.1

# Called when the node enters the scene tree for the first time.
func _ready():
	torsoSprite.texture = torsoSpriteTexture
	throwTimer.wait_time = throwDuration


func OnThrow():
	throwTimer.start()
	torsoSprite.texture = torsoThrowTexture

func OnThrowEnd():
	torsoSprite.texture = torsoSpriteTexture
