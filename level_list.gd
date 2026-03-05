class_name LevelList
extends Resource

@export var folder : String = "res://levels"

var levels : Dictionary = {}

func load() -> Dictionary:
	levels.clear()
	var dir := DirAccess.open(folder)
	if dir == null:
		printerr("Could not open folder") 
		return({})
	dir.list_dir_begin()
	for file: String in dir.get_files():
		levels.get_or_add(file.trim_suffix(".remap").trim_suffix(".tres"), dir.get_current_dir() + "/" + file)
	return(levels)
