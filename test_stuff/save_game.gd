class_name SaveGame
extends Node

@export var _save_location : String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var default_save_location = "user://Saved Games/" + ProjectSettings.get_setting("application/config/name")
	match OS.get_name():
		"Android":
			default_save_location = "user://train.track.puzzle"
	if _save_location == "":
		_save_location = default_save_location

func copy_to_save_location(filepath : String) -> void:
	var file = load(filepath)
	var file_name : String = filepath.get_file()
	var new_file_path = _save_location + "/" + file_name
	try_save_res(file, new_file_path)
	
func save_file(res : Resource, file_name : String) -> void:
	var new_file_path = _save_location + "/" + file_name
	try_save_res(res, new_file_path)

func load_file(file_name):
	var full_path = _save_location + "/" + file_name
	var content = load(full_path)
	return content

func try_save_res(res : Resource, filepath : String):
	if not DirAccess.dir_exists_absolute(filepath):
		DirAccess.make_dir_absolute(filepath)
	print(ResourceSaver.save(res,filepath))
