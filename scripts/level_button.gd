class_name LevelButton
extends Button

signal level_selected(level_name : String)

@export var level_name : String = 'level_01'

func _ready() -> void:
	add_to_group("LevelButtons")
	self.set_text(level_name.to_upper())

func _on_pressed() -> void:
	level_selected.emit(level_name)
