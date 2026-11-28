extends Control

@onready var render_info_label: Label = $RenderInfoLabel


func _ready() -> void:
	$VBoxContainer/PlayButton.pressed.connect(_on_play)
	$VBoxContainer/QuitButton.pressed.connect(_on_quit)
	RenderScale.render_scale_changed.connect(_on_render_scale_changed)
	_on_render_scale_changed(RenderScale.current_scale)

func _on_play() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")

func _on_quit() -> void:
	get_tree().quit()

func _on_render_scale_changed(new_scale: float) -> void:
	var render_resolution := RenderScale.get_render_resolution()
	var window_size := get_window().size
	var rendering_method := RenderingServer.get_current_rendering_method()
	var renderer_names := {
		"forward_plus": "Forward+",
		"mobile": "Mobile",
		"gl_compatibility": "Compatibility",
	}
	var renderer_name: String = renderer_names.get(rendering_method, rendering_method)

	if is_equal_approx(new_scale, 1.0):
		render_info_label.text = "Rendering with %s at native %dx%d" % [renderer_name, window_size.x, window_size.y]
	else:
		var upscaler_name := "bilinear" if rendering_method == "gl_compatibility" else "FSR"
		render_info_label.text = "Rendering with %s at %dx%d, upscaled to %dx%d (%s)" % [renderer_name, render_resolution.x, render_resolution.y, window_size.x, window_size.y, upscaler_name]
