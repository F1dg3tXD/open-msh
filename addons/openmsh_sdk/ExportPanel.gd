extends Control

@export var experience_name: String = "My Experience"
@export var experience_author: String = "Creator"
@export var experience_version: String = "1.0.0"
@export var entry_scene: String = "res://main.tscn"

signal export_started
signal export_completed(pck_path: String)
signal export_error(error_message: String)

func _ready() -> void:
	pass

func export_experience() -> void:
	if not ResourceLoader.exists(entry_scene):
		export_error.emit("Entry scene not found: " + entry_scene)
		return
	
	var experience_info = {
		"name": experience_name,
		"author": experience_author,
		"version": experience_version,
		"entry_scene": entry_scene,
		"created_at": Time.get_unix_time_from_system()
	}
	
	var json_path = "res://experience.json"
	var json_file = FileAccess.open(json_path, FileAccess.WRITE)
	if json_file == null:
		export_error.emit("Failed to create experience.json")
		return
	
	json_file.store_string(JSON.stringify(experience_info))
	json_file.close()
	
	export_completed.emit(json_path)

func open_experience_folder() -> void:
	OS.shell_open(ProjectSettings.globalize_path("res://"))