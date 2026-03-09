class_name SideTile
extends Label

@onready var background = $Background
@export var color_selection : ColorSelection 

func _ready() -> void:
	background.set_color(color_selection.side_tile_color)

func _change_color(color : Color) -> void:
	background.set_color(color)
