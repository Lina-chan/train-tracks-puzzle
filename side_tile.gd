class_name SideTile
extends Label

func _ready() -> void:
	pass

func _change_color(color : String) -> void:
	$Background.set_color(color)
