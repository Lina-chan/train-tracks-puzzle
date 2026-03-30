class_name LevelButton
extends Button

@export var level_display_name 	: String = 'level_01'
@export var level_name 			: String 
@export var completed_icon 		: CompressedTexture2D

func _ready() -> void:
	add_to_group("LevelButtons")
	self.set_text(level_display_name.to_upper())
	SignalBus.puzzle_solved.connect(_on_puzzle_solved)

func _on_pressed() -> void:
	SignalBus.level_selected.emit(level_name)

func _on_puzzle_solved(_level_name : String):
	if level_name == _level_name:
		set_button_icon(completed_icon)

func set_complete():
	set_button_icon(completed_icon)
