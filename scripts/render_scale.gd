extends Node

signal render_scale_changed(new_scale: float)

const MAX_RENDER_HEIGHT: float = 1200.0

var current_scale: float = 1.0

func _ready() -> void:
	get_window().size_changed.connect(_update_render_scale)
	_update_render_scale()

func _update_render_scale() -> void:
	var window_height := float(get_window().size.y)
	current_scale = clampf(MAX_RENDER_HEIGHT / window_height, 0.5, 1.0)
	get_window().scaling_3d_scale = current_scale
	render_scale_changed.emit(current_scale)

func get_render_resolution() -> Vector2i:
	return Vector2i(Vector2(get_window().size) * current_scale)
