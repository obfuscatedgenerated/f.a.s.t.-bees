extends Control


func _ready() -> void:
	$VBoxContainer/PlayButton.pressed.connect(_on_play)
	$VBoxContainer/QuitButton.pressed.connect(_on_quit)
	$VBoxContainer/HelpButton.pressed.connect(_on_help)
	
func _on_play() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")
	
func _on_quit() -> void:
	get_tree().quit()

func _on_help() -> void:
	get_tree().change_scene_to_file("res://scenes/how_play.tscn")
