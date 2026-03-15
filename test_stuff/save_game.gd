class_name SaveGame
extends Node

const save_path = "user://savegame.save"
const folder : String = "res://resources/persistent/"

signal game_save_started()
signal game_save_completed()
signal game_load_started()
signal game_load_completed()
signal could_not_load_game()

static func get_persistent_resources() -> Array[Resource]:
	var resources : Array[Resource] = []
	var dir := DirAccess.open(folder)
	if dir == null:
		printerr("Could not open folder") 
		return([])
	var files : Array = dir.get_files()
	for file: String in files:
		var path: String = dir.get_current_dir() + "/" + file
		var resource : Resource = ResourceLoader.load(_remap(path))
		resources.append(resource)
	return(resources)
	
func save_game():
	game_save_started.emit()
	var save_file = FileAccess.open(save_path, FileAccess.WRITE)
	var resources : Array[Resource] = get_persistent_resources()
	for res in resources:
		# Check the node has a save function.
		if !res.has_method("save"):
			print("persistent resource '%s' is missing a save() function, skipped" % res.resource_name)
			continue

		# Call the node's save function.
		var res_data : Dictionary = res.save()

		# JSON provides a static method to serialized JSON string.
		var json_string = JSON.stringify(res_data)

		# Store the save dictionary as a new line in the save file.
		save_file.store_line(json_string)
	game_save_completed.emit()
		
static func _remap(path) -> String:
	if not path.ends_with(".remap"):
		return path
	var __config_file = ConfigFile.new()
	__config_file.load(path)
	# Load the remapped file
	var __remapped_file_path = __config_file.get_value("remap", "path")
	__config_file = null
	return __remapped_file_path
	
func load_game():
	game_load_started.emit()
	if not FileAccess.file_exists(save_path):
		could_not_load_game.emit()
		return # Error! We don't have a save to load.

	# Load the file line by line and process that dictionary to restore
	# the object it represents.
	var save_file = FileAccess.open(save_path, FileAccess.READ)
	while save_file.get_position() < save_file.get_length():
		var json_string = save_file.get_line()
		# Creates the helper class to interact with JSON.
		var json = JSON.new()
		# Check if there is any error while parsing the JSON string, skip in case of failure.
		var parse_result = json.parse(json_string)
		if not parse_result == OK:
			print("JSON Parse Error: ", json.get_error_message(), " in ", json_string, " at line ", json.get_error_line())
			continue
		# Get the data from
		var res_data = json.data
		var new_res = _load_res(res_data["resource_path"])
		# Now we set the remaining variables.
		for i in res_data.keys():
			if i == "resource_path":
				continue
			new_res.set(i, res_data[i])
		#_save_res(new_res, res_data["resource_path"])
	game_load_completed.emit()
	

static func _load_res(path : String) -> Resource:
	print("Started loading %s" % path)
	var _res : Resource = ResourceLoader.load(path, "Resource", ResourceLoader.CACHE_MODE_IGNORE)
	print("Loaded %s" % path)
	return(_res)

static func _save_res(res : Resource, path : String) -> void:
	print ("Saving "+ path)
	var saving = ResourceSaver.save(res, path)
	if saving != OK:
		print('Error')
		print(saving)
	else:
		print("Saved %s" % path)
