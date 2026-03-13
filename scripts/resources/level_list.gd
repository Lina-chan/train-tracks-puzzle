class_name LevelList
extends Resource

@export var folder : String = "res://resources/levels"
@export var levels : Dictionary = {}
@export var for_tutorial : bool = false

func load() -> Dictionary:
	levels.clear()
	var dir := DirAccess.open(folder)
	if dir == null:
		printerr("Could not open folder") 
		return({})
	var files : Array = dir.get_files()
	for file: String in files:
		var path: String = dir.get_current_dir() + "/" + file
		var level: PuzzleLevel = ResourceLoader.load(_remap(path))
		var level_display_name: String
		if for_tutorial:
			level_display_name = level.name
		else:
			level_display_name = level.name +" "+ str(level.rows) +"x" + str(level.columns)
		levels.get_or_add(level_display_name, level)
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
