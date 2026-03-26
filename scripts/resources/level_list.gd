class_name LevelList
extends Resource

const levels_folder : String = "res://resources/levels"

@export var folder : String = "main"
@export var levels : DataFrame 
@export var for_tutorial : bool = false
#@export var levels_ordered_list : Array
var regex = RegEx.new()

func load_levels_from_folder() -> void:
	var completed_levels : Dictionary = LevelProgress.load_or_create()
	var _levels := DataFrame.new_df(PackedStringArray(["name", "number", "display_name", "path", "progress"]))
	var dir := DirAccess.open(levels_folder+"/"+folder)
	if dir == null:
		printerr("Could not open folder") 
	var files : Array = dir.get_files()
	for i in range(len(files)):
		var file: String = files[i]
		var path: String = dir.get_current_dir()+  "/" + file
		var remapped_path : String = ResourceManager.remap_path(path)
		var level_name : String = folder + "/" + file.get_slice(".",0)
		print(level_name)
		var level: PuzzleLevel = ResourceManager.load(remapped_path)
		var level_display_name: String
		if for_tutorial:
			level_display_name = level.name
		else:
			level_display_name = level.name +" "+ str(level.rows) +"x" + str(level.columns)
		var progress = completed_levels.has(level_name)
		_levels.add_row([level_name, _find_numbers(level_display_name), level_display_name, remapped_path, progress])
	levels = _levels
	levels.sort_by("number")
	var _indexes : Array = []
	for i in range(len(files)):
		_indexes.append(i)
	levels.add_column(_indexes,"index")

#func save():
	#var save_dict = {
		#"resource_path" : get_path(),
		#"levels_dict" : levels, #this was not updated with Dataframe thingy
		#"_test" : _test,
	#}
	#return save_dict

func set_level_completed(_level_name):
	var _level_index = levels.find(_level_name, "name")  
	levels.set_loc(true, _level_index, "progress")

func get_next_level_name(_old_level_name : String) -> String:
	var current_level_index = levels.find(_old_level_name, "name")
	var new_level_name : String
	for i in range(current_level_index, levels.size()):
		new_level_name = levels.get_loc(i,"name")
		if levels.get_loc(i,"progress"):
			continue
		else:
			return new_level_name
	return "Not Found"

func get_first_level_name() -> String:
	var new_level_name : String
	for i in range(levels.size()):
		new_level_name = levels.get_loc(i,"name")
		if levels.get_loc(i,"progress"):
			continue
		else:
			return new_level_name
	return "Not Found"
	
func name_to_path(_name : String) -> String:
	var _index : int = levels.find(_name, "name")
	var _path : String = levels.get_loc(_index, "path")
	#print(_name, ": ", _path)
	return _path
	
func name_to_display_name(_name : String) -> String:
	var _index : int = levels.find(_name, "name")
	return levels.get_loc(_index, "display_name")

func path_to_name(_path : String) -> String:
	var _index : int = levels.find(_path, "path")
	var _name : String = levels.get_loc(_index, "name")
	return _name

func _find_numbers(string : String) -> int:
	regex.compile("\\d+")
	var all_numbers_found = regex.search_all(string)
	for number in all_numbers_found:
		var number_found = int(number.get_string())
		return number_found
	return 0
