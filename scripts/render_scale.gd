extends Node

const MAX_RENDER_HEIGHT: float = 1080.0

func _ready() -> void:
	get_window().size_changed.connect(_update_render_scale)
	_update_render_scale()

func _update_render_scale() -> void:
	var window_height := float(get_window().size.y)
	get_window().scaling_3d_scale = clampf(MAX_RENDER_HEIGHT / window_height, 0.5, 1.0)
