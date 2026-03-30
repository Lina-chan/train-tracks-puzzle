extends Control

@export var color_selection	: ColorSelection
@export var color_rect		: ColorRect 

func _ready() -> void:
	color_rect.color = color_selection.win_screen_color

func _on_start_again_pressed() -> void:
	hide()

func _on_back_pressed() -> void:
	hide()

func _on_levels_pressed() -> void:
	hide()

func _on_next_level_pressed() -> void:
	hide()
