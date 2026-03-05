extends Control

signal back_to_menu()
signal level_selected(level_name)

@export var level_list_res: LevelList
@export var button_scene : PackedScene
@export var color_selection : ColorSelection 

@onready var back_ground: ColorRect = $BackGround
@onready var buttons_container = $MarginContainer/VBoxContainer/MarginContainer2/MenuButtons/VBoxContainer
@onready var levels: Dictionary = {}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	back_ground.color = color_selection.level_selection_color
	for button in get_tree().get_nodes_in_group("LevelButtons"):
		button.queue_free()
	
	levels = level_list_res.load()
	for level in levels.keys():
		var button: LevelButton = button_scene.instantiate()
		button.level_name = level
		buttons_container.add_child(button)
		button.level_selected.connect(_on_level_selected)

func _on_back() -> void:
	back_to_menu.emit()

func _on_level_selected(level_name:String):
	level_selected.emit(level_name)
