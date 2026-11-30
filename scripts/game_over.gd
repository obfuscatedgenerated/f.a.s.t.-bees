class_name EndScreen
extends Control

@onready var headline = $TextureRect2


@export var tweenDuration : float = 2.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	headline.position = Vector2(1, 593.19)
	var tween = get_tree().create_tween()
	tween.tween_property(headline, "position", Vector2(1, 415), tweenDuration)


func _on_button_pressed() -> void:
	var level = get_tree().root.get_node_or_null("World")
	if level:
		level.queue_free()
	get_tree().change_scene_to_file("res://scenes/mainMenu.tscn")
	queue_free()


func _on_replay_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")
	queue_free()
