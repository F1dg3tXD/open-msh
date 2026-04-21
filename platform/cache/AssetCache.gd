extends Node

var cache_dir: String = "user://cache"
var max_cache_size_mb: int = 1024

func _ready() -> void:
	_init_cache_directory()

func _init_cache_directory() -> void:
	var dir = DirAccess.open(cache_dir)
	if dir == null:
		DirAccess.make_dir_recursive_absolute(cache_dir)

func get_cached_path(experience_id: String, filename: String) -> String:
	return cache_dir + "/" + experience_id + "_" + filename

func is_cached(experience_id: String, filename: String) -> bool:
	var path = get_cached_path(experience_id, filename)
	return FileAccess.file_exists(path)

func get_cache_size() -> int:
	var dir = DirAccess.open(cache_dir)
	if dir == null:
		return 0
	
	var total_size = 0
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if dir.current_is_dir():
			file_name = dir.get_next()
			continue
		var file_path = cache_dir + "/" + file_name
		var file = FileAccess.open(file_path, FileAccess.READ)
		if file:
			total_size += file.get_length()
			file.close()
		file_name = dir.get_next()
	
	dir.list_dir_end()
	return total_size

func clear_cache() -> void:
	var dir = DirAccess.open(cache_dir)
	if dir == null:
		return
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if dir.current_is_dir():
			file_name = dir.get_next()
			continue
		dir.remove(file_name)
		file_name = dir.get_next()
	
	dir.list_dir_end()

func delete_experience_cache(experience_id: String) -> void:
	var dir = DirAccess.open(cache_dir)
	if dir == null:
		return
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if dir.current_is_dir():
			file_name = dir.get_next()
			continue
		if file_name.begins_with(experience_id + "_"):
			dir.remove(file_name)
		file_name = dir.get_next()
	
	dir.list_dir_end()