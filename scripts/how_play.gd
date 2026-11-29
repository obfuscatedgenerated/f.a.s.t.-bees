extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#$VBoxContainer/BackButton.pressed.connect(_back_menu)
	$DesktopHint/Content/Buttons/BackButton.pressed.connect(_back_menu)
	
func _back_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/mainMenu.tscn")
