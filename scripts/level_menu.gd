extends Control

@export var level_list_res	: LevelList
@export var button_scene 	: PackedScene
@export var color_selection : ColorSelection 
@export var main 			: Control
@onready var levels			: DataFrame

@export_subgroup("Nodes")
@export var background: ColorRect
@export var buttons_container : Container
var levels_ordered_list : Array

func _ready() -> void:
	SignalBus.puzzle_solved.connect(_on_puzzle_solved)
	SignalBus.level_progress_changed.connect(_on_level_progress_changed)
	level_list_res.load_levels_from_folder()
	levels = level_list_res.levels
	background.color = color_selection.level_selection_color
	for button in get_tree().get_nodes_in_group("LevelButtons"):
		button.queue_free()
	for i in range(levels.size()):
		var button: LevelButton = button_scene.instantiate()
		button.level_display_name = levels.get_loc(i, "display_name")
		button.level_name = levels.get_loc(i, "name")
		if levels.get_loc(i, "progress"):
			button.set_complete()
		buttons_container.add_child(button)

func _on_back() -> void:
	SignalBus.back_to_menu.emit()

func _on_puzzle_solved(_level_name: String):
	level_list_res.set_level_completed(_level_name)

func _on_level_progress_changed():
	var buttons : Array = get_tree().get_nodes_in_group("LevelButtons")
	var completed_levels : Dictionary = LevelProgress.load_or_create()
	for button in buttons:
		var level_name : String = button.level_name
		var completed = completed_levels.has(level_name)
		if not completed:
			continue
		button.set_complete()
