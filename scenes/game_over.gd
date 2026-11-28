class_name LoseScreen
extends Control

@onready var headline = $TextureRect2


@export var tweenDuration : float = 2.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	headline.position = Vector2(1, 593.19)
	var tween = get_tree().create_tween()
	tween.tween_property(headline, "position", Vector2(1, 415), tweenDuration)
