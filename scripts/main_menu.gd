extends Control

const SETTINGS_PATH: String = "user://settings.cfg"
const WORLD_SCENE_PATH: String = "res://scenes/world.tscn"

@export var desktop_download_url: String = "https://jolliepete.itch.io/fast-bees"

@onready var render_info_label: Label = $RenderInfoLabel
@onready var desktop_hint: PanelContainer = $DesktopHint
@onready var download_button: Button = $DesktopHint/Content/Buttons/DownloadButton
@onready var dismiss_button: Button = $DesktopHint/Content/Buttons/DismissButton
@onready var loading_screen: CanvasLayer = $LoadingScreen
@onready var loading_progress_bar: ProgressBar = $LoadingScreen/Content/ProgressBar
@onready var endless_button: Button = $VBoxContainer/EndlessButton

const UNLOCK_TAPS: int = 5
const UNLOCK_TAP_GAP_MS: int = 600

@onready var secret_bee: TextureRect = $Splash/RightBee

var bee_taps: int = 0
var last_bee_tap_ms: int = 0

var is_loading_world: bool = false


func _ready() -> void:
	endless_button.disabled = !SaveData.is_endless_unlocked()
	if endless_button.disabled:
		endless_button.tooltip_text = "Beat normal mode to unlock endless!"
	
	download_button.pressed.connect(_on_download_desktop)
	dismiss_button.pressed.connect(_on_dismiss_desktop_hint)
	RenderScale.render_scale_changed.connect(_on_render_scale_changed)
	_on_render_scale_changed(RenderScale.current_scale)

	download_button.visible = desktop_download_url != ""
	desktop_hint.visible = _should_show_desktop_hint()
	loading_screen.visible = false
	set_process(false)
	
	secret_bee.mouse_filter = Control.MOUSE_FILTER_STOP
	secret_bee.gui_input.connect(_on_secret_bee_input)

func _process(_delta: float) -> void:
	var progress: Array = []
	var load_status := ResourceLoader.load_threaded_get_status(WORLD_SCENE_PATH, progress)

	match load_status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			loading_progress_bar.value = progress[0]
		ResourceLoader.THREAD_LOAD_LOADED:
			set_process(false)
			loading_progress_bar.value = 1.0
			var world_scene := ResourceLoader.load_threaded_get(WORLD_SCENE_PATH) as PackedScene
			get_tree().change_scene_to_packed(world_scene)
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			set_process(false)
			push_error("Failed to load world scene: %s" % WORLD_SCENE_PATH)
			loading_screen.visible = false
			is_loading_world = false

func _on_play(endless: bool = false) -> void:
	if is_loading_world:
		return
	is_loading_world = true
	loading_progress_bar.value = 0.0
	loading_screen.visible = true
	GameSession.endless = endless
	print("Endless: ", endless)
	ResourceLoader.load_threaded_request(WORLD_SCENE_PATH)
	set_process(true)
	
func _on_help() -> void:
	get_tree().change_scene_to_file("res://scenes/help.tscn")

func _on_quit() -> void:
	get_tree().quit()

func _on_render_scale_changed(new_scale: float) -> void:
	var render_resolution : Vector2i = RenderScale.get_render_resolution()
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

func _on_secret_bee_input(event: InputEvent) -> void:
	var mouse_event := event as InputEventMouseButton
	if mouse_event == null or not mouse_event.pressed or mouse_event.button_index != MOUSE_BUTTON_LEFT:
		return

	var now_ms := Time.get_ticks_msec()
	if now_ms - last_bee_tap_ms > UNLOCK_TAP_GAP_MS:
		bee_taps = 0
	last_bee_tap_ms = now_ms
	bee_taps += 1

	_wiggle_bee(0.1)
	if bee_taps >= UNLOCK_TAPS and not SaveData.is_endless_unlocked():
		SaveData.unlock_endless()
		_wiggle_bee(0.5)
		endless_button.disabled = false
		endless_button.tooltip_text = ""

func _wiggle_bee(strength: float) -> void:
	var start_rotation := secret_bee.rotation
	var wiggle_tween := create_tween()
	wiggle_tween.tween_property(secret_bee, "rotation", start_rotation + strength, 0.05)
	wiggle_tween.tween_property(secret_bee, "rotation", start_rotation - strength, 0.1)
	wiggle_tween.tween_property(secret_bee, "rotation", start_rotation, 0.05)
	
