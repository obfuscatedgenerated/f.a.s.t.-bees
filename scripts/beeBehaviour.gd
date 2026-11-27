extends Node2D

var mouseposition

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	mouseposition = get_local_mouse_position()
	position += mouseposition * delta * 0.1
