class_name EndScreen
extends Control

@onready var headline = $TextureRect2


@export var tweenDuration : float = 2.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var endless_label: Label = get_node_or_null("TextureRect2/EndlessJustUnlocked")
	if endless_label and GameSession.just_unlocked_endless:
		endless_label.visible = true
		GameSession.just_unlocked_endless = false
	
	var score_label: RichTextLabel = get_node_or_null("EndlessSpeech/EndlessScore")
	if score_label and GameSession.endless:
		score_label.text = "Your endless mode score was:\n[b]%s[/b]\n[i](you lasted %.1f seconds)[/i]" % [GameSession.endless_score_fmt, GameSession.endless_time]
		$EndlessSpeech.visible = true
	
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
