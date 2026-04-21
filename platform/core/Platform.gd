extends Node

var player_session: Dictionary = {}
var global_config: Dictionary = {}
var is_server: bool = false

func _ready() -> void:
	global_config = {
		"graphics_quality": "medium",
		"master_volume": 1.0,
		"music_volume": 0.8,
		"sfx_volume": 1.0,
		"max_players": 100,
		"tick_rate": 60
	}

func get_local_time() -> Dictionary:
	var now = Time.get_datetime_dict_from_system()
	return {
		"year": now.year,
		"month": now.month,
		"day": now.day,
		"hour": now.hour,
		"minute": now.minute,
		"second": now.second,
		"unix_time": Time.get_unix_time_from_system()
	}

func get_battery() -> Dictionary:
	return {
		"level": -1,
		"charging": false,
		"available": false
	}

func get_device_type() -> String:
	var os_name = OS.get_name()
	match os_name:
		"Android", "iOS":
			return "mobile"
		"Windows", "macOS", "Linux":
			return "desktop"
		"Web":
			return "web"
		_:
			return "unknown"

func set_graphics_quality(quality: String) -> void:
	global_config["graphics_quality"] = quality
	GraphicsSettings.apply_quality(quality)

func get_graphics_quality() -> String:
	return global_config["graphics_quality"]

func start_player_session(user_id: String, username: String) -> void:
	player_session = {
		"user_id": user_id,
		"username": username,
		"connected_at": Time.get_unix_time_from_system()
	}

func get_player_session() -> Dictionary:
	return player_session

func is_player_logged_in() -> bool:
	return not player_session.is_empty()

func logout() -> void:
	player_session.clear()
