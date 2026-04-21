extends Node

const QUALITY_PRESETS = {
	"low": {
		"shadow_quality": 0,
		"texture_quality": 0,
		"anti_aliasing": 0,
		"ssao": false,
		"ssil": false,
		"max_fps": 30
	},
	"medium": {
		"shadow_quality": 1,
		"texture_quality": 1,
		"anti_aliasing": 1,
		"ssao": false,
		"ssil": false,
		"max_fps": 60
	},
	"high": {
		"shadow_quality": 2,
		"texture_quality": 2,
		"anti_aliasing": 2,
		"ssao": true,
		"ssil": true,
		"max_fps": 144
	}
}

func apply_quality(quality: String) -> void:
	var preset = QUALITY_PRESETS.get(quality, QUALITY_PRESETS["medium"])
	
	RenderingServer.set_default_clear_color(Color(0.1, 0.1, 0.1))
	
	if Engine.get_max_fps() != preset["max_fps"]:
		Engine.set_max_fps(preset["max_fps"])
	
	_apply_rendering_settings(preset)

func _apply_rendering_settings(preset: Dictionary) -> void:
	var viewport = get_viewport()
	var environment = viewport.get_world_3d().environment
	
	if environment:
		environment.shadow_enabled = preset["shadow_quality"] > 0
		environment.ssao_enabled = preset["ssao"]
		environment.ssil_enabled = preset["ssil"]
	
	match preset["anti_aliasing"]:
		0:
			viewport.msaa_3d = Viewport.MSAA_DISABLED
		1:
			viewport.msaa_3d = Viewport.MSAA_2X
		2:
			viewport.msaa_3d = Viewport.MSAA_4X

func get_quality_preset(quality: String) -> Dictionary:
	return QUALITY_PRESETS.get(quality, QUALITY_PRESETS["medium"])

func get_available_qualities() -> Array:
	return QUALITY_PRESETS.keys()