extends Control
signal back_to_menu()

@export var color_selection : ColorSelection 

@export_subgroup("Nodes")
@export var background: ColorRect
@export var part_1: Container 
@export var part_2: Container 
@export var part_3: Container 
@export var end_button : Button
@export var prev_button : Button
@export var next_button : Button

var p1_done : bool = 0
var p2_done : bool = 0

func _ready() -> void:
	background.color = color_selection.tutorial_color
	prev_button.hide()
	next_button.hide()
	end_button.hide()
	part_1.visible = true
	part_2.visible = false
	part_3.visible = false

func _on_back() -> void:
	back_to_menu.emit()
	self.hide()

func _on_next_pressed() -> void:
	if part_2.visible:
		show_p3()
	if part_1.visible:
		show_p2()
	prev_button.show()

func _on_prev_pressed() -> void:
	if part_2.visible:
		show_p1()
	if part_3.visible:
		show_p2()
	next_button.show()

func _on_puzzle_1_solved() -> void:
	p1_done = true
	next_button.show()
	
func _on_puzzle_2_solved() -> void:
	p2_done = true
	next_button.show()

func _on_puzzle_3_solved() -> void:
	end_button.show()


func show_p1():
	part_1.visible = true
	part_2.visible = false
	part_3.visible = false
	prev_button.hide()
	
func show_p2():
	part_1.visible = false
	part_2.visible = true
	part_3.visible = false
	if not p2_done:
		next_button.hide()
		
func show_p3():
	prev_button.show()
	part_1.visible = false
	part_2.visible = false
	part_3.visible = true
	next_button.hide()
