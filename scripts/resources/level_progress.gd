class_name LevelProgress
extends Resource

@export var completed_levels : Dictionary

func save():
	var save_dict = {
		"resource_path" : get_path(),
		"completed_levels" : completed_levels,
	}
	return save_dict

func add_level(level_UID) -> void:
	completed_levels.get_or_add(level_UID, true)
	changed.emit()
