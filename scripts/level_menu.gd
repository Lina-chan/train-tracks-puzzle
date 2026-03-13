extends Control

signal back_to_menu()
signal level_selected(level_name)

@export var level_list_res	: LevelList
@export var button_scene 	: PackedScene
@export var color_selection : ColorSelection 
@onready var levels: Dictionary = {}

@export_subgroup("Nodes")
@export var background: ColorRect
@export var buttons_container : Container

var regex = RegEx.new()

func _ready() -> void:
	background.color = color_selection.level_selection_color
	for button in get_tree().get_nodes_in_group("LevelButtons"):
		button.queue_free()
	levels = level_list_res.load()
	var level_list : Array = levels.keys()
	level_list.sort_custom(sort_levels)
	for level in level_list:
		var button: LevelButton = button_scene.instantiate()
		button.level_name = level
		buttons_container.add_child(button)
		button.level_selected.connect(_on_level_selected)

func _on_level_selected(level_name:String):
	level_selected.emit(level_name)

func _on_back() -> void:
	back_to_menu.emit()

func sort_levels(a, b):
	var a_int : int = find_numbers(a)
	var b_int : int = find_numbers(b)
	if  a_int < b_int:
		return true
	return false
	
func find_numbers(string : String) -> int:
	regex.compile("\\d+")
	var all_numbers_found = regex.search_all(string)
	for number in all_numbers_found:
		var number_found = int(number.get_string())
		return number_found
	return 0
