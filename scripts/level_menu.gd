extends Control

signal back_to_menu()
signal level_selected(level_UID : String)

@export var level_list_res	: LevelList
@export var level_progress 	: LevelProgress
@export var button_scene 	: PackedScene
@export var color_selection : ColorSelection 
@export var icon 			: CompressedTexture2D
@onready var levels: Dictionary = {}

@export_subgroup("Nodes")
@export var background: ColorRect
@export var buttons_container : Container
var levels_ordered_list : Array

func _ready() -> void:
	level_progress.changed.connect(on_level_progress_changed)
	print("res connected")
	level_list_res.load_levels_from_folder()
	levels = level_list_res.levels
	levels_ordered_list = level_list_res.levels_ordered_list
	background.color = color_selection.level_selection_color
	for button in get_tree().get_nodes_in_group("LevelButtons"):
		button.queue_free()
	for level_name in levels_ordered_list:
		var button: LevelButton = button_scene.instantiate()
		button.level_name = level_name
		button.set_meta("level_UID",levels.find_key(level_name))
		buttons_container.add_child(button)
		button.level_selected.connect(_on_level_selected)
	

func _on_level_selected(level_UID: String):
	level_selected.emit(level_UID)

func _on_back() -> void:
	back_to_menu.emit()

func on_level_progress_changed():
	print("got change signal")
	var completed_levels : Dictionary = level_progress.completed_levels
	for button in get_tree().get_nodes_in_group("LevelButtons"):
		var level_UID : String = button.get_meta("level_UID")
		var completed = completed_levels.has(level_UID)
		if not completed:
			continue
		button.set_button_icon(icon)
