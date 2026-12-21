extends XROrigin3D

@onready var camera: XRCamera3D = $Camera
@onready var menu_panel: XRToolsViewport2DIn3D = $MenuPanel
@onready var menu_viewport: SubViewport = $MenuPanel/Viewport

@export var vr_world_scale: float = 3.5

var active: bool = false


func _ready() -> void:
	var oxr := XRServer.find_interface("OpenXR")
	active = oxr != null and oxr.is_initialized()
	if not active:
		visible = false
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	world_scale = vr_world_scale
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	camera.make_current()
	get_viewport().use_xr = true
	get_tree().root.child_entered_tree.connect(_on_root_child_added)
	_on_root_child_added.call_deferred(get_tree().current_scene)


func _on_root_child_added(node: Node) -> void:
	if node is Control:
		_move_to_panel.call_deferred(node)
	elif node is Node3D:
		_set_panel_shown(false)


func _move_to_panel(menu: Control) -> void:
	if menu == null or menu.get_parent() == menu_viewport:
		return
	menu.reparent(menu_viewport, false)
	_set_panel_shown(true)


func _set_panel_shown(shown: bool) -> void:
	menu_panel.visible = shown
	menu_panel.enabled = shown
