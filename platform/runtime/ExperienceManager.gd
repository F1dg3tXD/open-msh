extends Node

signal experience_loaded(experience_name: String)
signal experience_unloaded()
signal experience_load_error(error: String)

var current_experience: Node = null
var current_experience_info: Dictionary = {}
var experience_root: Node = null
var loaded_pcks: Array = []

func _init() -> void:
	experience_root = Node.new()
	experience_root.name = "ExperienceRoot"

func _ready() -> void:
	get_tree().root.call_deferred("add_child", experience_root)

static func load_experience(pck_path: String, json_path: String) -> bool:
	if not FileAccess.file_exists(pck_path):
		push_error("PCK file not found: " + pck_path)
		return false
	
	if not FileAccess.file_exists(json_path):
		push_error("Experience JSON not found: " + json_path)
		return false
	
	var json_file = FileAccess.open(json_path, FileAccess.READ)
	var json_text = json_file.get_as_text()
	json_file.close()
	
	var json_obj = JSON.new()
	var parse_result = json_obj.parse(json_text)
	if parse_result != OK:
		push_error("Failed to parse experience.json")
		return false
	
	var info: Dictionary = json_obj.get_data()
	
	var pack_loaded = ProjectSettings.load_resource_pack(pck_path)
	if not pack_loaded:
		push_error("Failed to load PCK: " + pck_path)
		return false
	
	var entry_scene_path: String = info.get("entry_scene", "")
	if entry_scene_path.is_empty():
		push_error("No entry_scene in experience.json")
		return false
	
	if not ResourceLoader.exists(entry_scene_path):
		push_error("Entry scene not found: " + entry_scene_path)
		return false
	
	return true

func unload_experience() -> void:
	if current_experience != null:
		current_experience.queue_free()
		current_experience = null
	
	loaded_pcks.clear()
	current_experience_info.clear()
	experience_unloaded.emit()

func get_current_experience_info() -> Dictionary:
	return current_experience_info

func is_experience_loaded() -> bool:
	return current_experience != null

func get_experience_root() -> Node:
	return experience_root
