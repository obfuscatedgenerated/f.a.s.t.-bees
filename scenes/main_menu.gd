extends Control

const SETTINGS_PATH: String = "user://settings.cfg"

@export var desktop_download_url: String = "https://jolliepete.itch.io/fast-bees"

@onready var render_info_label: Label = $RenderInfoLabel
@onready var desktop_hint: PanelContainer = $DesktopHint
@onready var download_button: Button = $DesktopHint/Content/Buttons/DownloadButton
@onready var dismiss_button: Button = $DesktopHint/Content/Buttons/DismissButton


func _ready() -> void:
	$VBoxContainer/PlayButton.pressed.connect(_on_play)
	$VBoxContainer/QuitButton.pressed.connect(_on_quit)
	download_button.pressed.connect(_on_download_desktop)
	dismiss_button.pressed.connect(_on_dismiss_desktop_hint)
	RenderScale.render_scale_changed.connect(_on_render_scale_changed)
	_on_render_scale_changed(RenderScale.current_scale)

	download_button.visible = desktop_download_url != ""
	desktop_hint.visible = _should_show_desktop_hint()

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
		render_info_label.text = "%s · Rendering at native %dx%d" % [renderer_name, window_size.x, window_size.y]
	else:
		var upscaler_name := "bilinear" if rendering_method == "gl_compatibility" else "FSR"
		render_info_label.text = "%s · Rendering at %dx%d, upscaled to %dx%d (%s)" % [renderer_name, render_resolution.x, render_resolution.y, window_size.x, window_size.y, upscaler_name]

func _should_show_desktop_hint() -> bool:
	if not OS.has_feature("web"):
		return false
	var is_desktop_browser := OS.has_feature("web_windows") or OS.has_feature("web_macos") or OS.has_feature("web_linuxbsd")
	if not is_desktop_browser:
		return false
	var settings := ConfigFile.new()
	settings.load(SETTINGS_PATH)
	return not settings.get_value("hints", "desktop_hint_dismissed", false)

func _on_download_desktop() -> void:
	OS.shell_open(desktop_download_url)

func _on_dismiss_desktop_hint() -> void:
	desktop_hint.visible = false
	var settings := ConfigFile.new()
	settings.load(SETTINGS_PATH)
	settings.set_value("hints", "desktop_hint_dismissed", true)
	settings.save(SETTINGS_PATH)
