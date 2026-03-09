class_name LevelList
extends Resource

@export var folder : String = "res://resources/levels"
@export var levels : Dictionary = {}

func load() -> Dictionary:
	levels.clear()
	var dir := DirAccess.open(folder)
	if dir == null:
		printerr("Could not open folder") 
		return({})
	for file: String in dir.get_files():
		var level_name = file.trim_suffix(".remap").trim_suffix(".tres")
		var path = dir.get_current_dir() + "/" + file
		levels.get_or_add(level_name, _remap(path))
	return(levels)

func _remap(path) -> String:
	if not path.ends_with(".remap"):
		return path
	var __config_file = ConfigFile.new()
	__config_file.load(path)
	# Load the remapped file
	var __remapped_file_path = __config_file.get_value("remap", "path")
	__config_file = null
	return __remapped_file_path
