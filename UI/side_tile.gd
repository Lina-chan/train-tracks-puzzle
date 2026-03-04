class_name SideTile
extends Label

@onready var background = $Background

func _ready() -> void:
	pass

func _change_color(color : String) -> void:
	background.set_color(color)
