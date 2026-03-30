class_name SideTile
extends PanelContainer

@export var color_selection : ColorSelection 
@export var start_text : String = "0"

@export_subgroup("Nodes")
@export var label: Label
@export var background : ColorRect


var text : String = "0":
	set(value):
		if text != value:
			label.set_text(str(value))
			text = value

func _ready() -> void:
	label.set_text(str(start_text))
	background.set_color(color_selection.side_tile_color)

func _change_color(color : Color) -> void:
	background.set_color(color)


func _on_item_rect_changed() -> void:
	if size > Vector2(80,80):
		label.add_theme_font_size_override("font_size", 60)
	else:
		label.remove_theme_font_size_override("font_size")
