class_name LevelList
extends Resource

const levels_folder : String = "res://resources/levels"

@export var folder : String = "main"
@export var levels : Dictionary 
@export var for_tutorial : bool = false
@export var _test : String
@export var levels_ordered_list : Array
var regex = RegEx.new()

func load_levels_from_folder() -> void:
	var _levels : Dictionary
	var dir := DirAccess.open(levels_folder+"/"+folder)
	if dir == null:
		printerr("Could not open folder") 
	var files : Array = dir.get_files()
	for file: String in files:
		var path: String = dir.get_current_dir()+  "/" + file
		print("\nOld path "+path)
		var remapped_path : String = ResourceManager.remap_path(path)
		print("New path "+remapped_path)
		var level_UID :String = ResourceManager.path_to_uid(remapped_path)
		print("Old path UID " + ResourceManager.path_to_uid(path))
		print("UID " + level_UID)
		var level: PuzzleLevel = ResourceManager.load(remapped_path)
		var level_display_name: String
		if for_tutorial:
			level_display_name = level.name
		else:
			level_display_name = level.name +" "+ str(level.rows) +"x" + str(level.columns)
		_levels.get_or_add(level_UID, level_display_name)
	levels = _levels
	_update_level_names()
	
func _update_level_names() -> void:
	var _levels_ordered_list : Array = levels.values()
	_levels_ordered_list.sort_custom(_sort_levels)
	levels_ordered_list = _levels_ordered_list



func save():
	var save_dict = {
		"resource_path" : get_path(),
		"levels_dict" : levels,
		"_test" : _test,
	}
	return save_dict

func _sort_levels(a, b):
	var a_int : int = _find_numbers(a)
	var b_int : int = _find_numbers(b)
	if  a_int < b_int:
		return true
	return false
	
func _find_numbers(string : String) -> int:
	regex.compile("\\d+")
	var all_numbers_found = regex.search_all(string)
	for number in all_numbers_found:
		var number_found = int(number.get_string())
		return number_found
	return 0
	
func get_next_level_UID(_old_level_UID : String) -> String:
	var completed_levels : Dictionary = LevelProgress.load_or_create()
	var current_level_name  = levels.get(_old_level_UID)
	var new_level_name : String
	var found_it :  bool = false
	for i in range(levels_ordered_list.size()):
		if current_level_name == levels_ordered_list[i]:
			found_it = true
			continue
		if found_it:
			new_level_name = levels_ordered_list[i]
			var level_UID : String = levels.find_key(new_level_name)
			if completed_levels.has(level_UID):
				continue
			else:
				return level_UID
	return "Not Found"

func get_first_level_UID() -> String:
	var completed_levels : Dictionary = LevelProgress.load_or_create()
	var new_level_name : String = levels_ordered_list[0]
	var _level_UID : String = levels.find_key(new_level_name)
	if not completed_levels.has(_level_UID):
		return _level_UID
	for i in range(levels_ordered_list.size()):
		new_level_name = levels_ordered_list[i]
		_level_UID = levels.find_key(new_level_name)
		if completed_levels.has(_level_UID):
			continue
		else:
			return _level_UID
	return "Not Found"
	
