class_name FlexBoxContainer
extends BoxContainer

@export var _expand : bool
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var _vertical = vertical
	var _width : float = get_viewport().get_visible_rect().size.x
	var _height : float = get_viewport().get_visible_rect().size.y
	if _width > _height:
		vertical = 1 - int(_vertical)
					#SIZE_EXPAND
	else:
		vertical = int(_vertical)
	
