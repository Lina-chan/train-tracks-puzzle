extends Control

signal back_to_menu()

@export var color_selection : ColorSelection 
@onready var background: ColorRect = $Background

@onready var part_1: PanelContainer = $"MarginContainer/VBoxContainer/MarginContainer2/TabContainer/Part 1"
@onready var button: HBoxContainer = $"MarginContainer/VBoxContainer/MarginContainer2/TabContainer/Part 1/Vbox/ButtonContainer1"

@onready var part_2: PanelContainer = $"MarginContainer/VBoxContainer/MarginContainer2/TabContainer/Part 2"
@onready var button2: Button = $"MarginContainer/VBoxContainer/MarginContainer2/TabContainer/Part 2/Vbox/ButtonContainer2/Next"

@onready var part_3: PanelContainer = $"MarginContainer/VBoxContainer/MarginContainer2/TabContainer/Part 3"
@onready var end: Button = $"MarginContainer/VBoxContainer/MarginContainer2/TabContainer/Part 3/Vbox/ButtonContainer3/End"

func _ready() -> void:
	background.color = color_selection.tutorial_color
	part_1.show()

func _on_back() -> void:
	back_to_menu.emit()
	self.hide()

func _on_puzzle_1_solved() -> void:
	button.show()

func _on_next_p1_pressed() -> void:
	part_2.show()

func _on_prev_p2_pressed() -> void:
	part_1.show()

func _on_puzzle_2_solved() -> void:
	button2.show()

func _on_next_p2_pressed() -> void:
	part_3.show()

func _on_puzzle_3_solved() -> void:
	end.show()

func _on_prev_p3_pressed() -> void:
	part_2.show()
