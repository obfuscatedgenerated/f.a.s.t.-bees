extends WorldEnvironment

@export var web_environment: Environment
@export var dust_particles: GPUParticles3D
@export var camera: Camera3D

func _ready() -> void:
	if RenderingServer.get_current_rendering_method() != "gl_compatibility":
		return
	if web_environment:
		environment = web_environment
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_HARD)
	RenderingServer.directional_shadow_atlas_set_size(2048, true)
	if dust_particles:
		dust_particles.visible = false
	if camera and camera.attributes is CameraAttributesPractical:
		camera.attributes.dof_blur_far_enabled = false
