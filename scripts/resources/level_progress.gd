class_name LevelProgress

const save_path : String = "user://level_progress.save"

static func add_level(level_name) -> bool:
	# Returns if the level was added or not
	var completed_dict : Dictionary = {}
	var json = JSON.new()
	var saved_progress = FileAccess.open(save_path, FileAccess.READ_WRITE)
	while saved_progress.get_position() < saved_progress.get_length():
		var json_string = saved_progress.get_line()
		# Creates the helper class to interact with JSON.
		# Check if there is any error while parsing the JSON string, skip in case of failure.
		var parse_result = json.parse(json_string)
		if not parse_result == OK:
			print("JSON Parse Error: ", json.get_error_message(), " in ", json_string, " at line ", json.get_error_line())
			continue
		completed_dict.merge(json.data, true)
	if not completed_dict.has(level_name):
		var json_string = JSON.stringify({level_name: true})
		saved_progress.store_line(json_string)
		return true
	return false


static func load_or_create() -> Dictionary:
	# Returns the level list if loaded correctly, otherwise empty Dictionary
	var completed_dict : Dictionary = {}
	var json = JSON.new()
	if not FileAccess.file_exists(save_path):
		FileAccess.open(save_path, FileAccess.WRITE)
		return {} # Error! We don't have a save to load.
	var saved_progress = FileAccess.open(save_path, FileAccess.READ)
	while saved_progress.get_position() < saved_progress.get_length():
		var json_string = saved_progress.get_line()
		var parse_result = json.parse(json_string)
		if not parse_result == OK:
			print("JSON Parse Error: ", json.get_error_message(), " in ", json_string, " at line ", json.get_error_line())
			continue
		completed_dict.merge(json.data, true)
	return completed_dict
