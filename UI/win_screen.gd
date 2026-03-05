extends Control

signal restart()

@export var color_selection : ColorSelection 
@onready var background: ColorRect = $Background
@onready var color_rect_2: ColorRect = $ColorRect2
@onready var color_rect_3: ColorRect = $MarginContainer/Label/ColorRect3


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	background.color = color_selection.win_screen_bg_color
	color_rect_2.color = color_selection.win_screen_color
	color_rect_3.color = color_selection.win_screen_color

func _on_start_again_pressed() -> void:
	restart.emit()
	self.hide()
