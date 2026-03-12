class_name ColorSelection
extends Resource

@export var main_menu_color : Color
@export var level_selection_color : Color
@export var tutorial_color : Color
@export var gameplay_ui_background_color: Color
@export var gameplay_background_color : Color
@export var game_title_bg_color : Color
@export var win_screen_color : Color
@export var win_screen_bg_color : Color
@export var side_tile_color : Color
@export var side_tile_color_bad : Color
@export var side_tile_color_good : Color
@export var side_tile_color_almost_good : Color
@export var locked_grid_cell_color : Color
@export var selected_cell_color : Color

@export_subgroup("MeasureModeDetails")
@export var measure_mode_font : FontFile
@export var measure_mode_font_size : int

enum ConstraintColorName {NEUTRAL, BAD, ALMOST_GOOD, GOOD}

func get_color_code(name : ConstraintColorName):
	var color : Color
	match name:
		ConstraintColorName.NEUTRAL			: 
			color = side_tile_color
		ConstraintColorName.BAD				: 
			color = side_tile_color_bad
		ConstraintColorName.ALMOST_GOOD		: 
			color = side_tile_color_almost_good
		ConstraintColorName.GOOD			: 
			color = side_tile_color_good
	return color

func codes_to_colors(array_to_convert : Array) -> Array[Color]:
	var colors : Array[Color] = []
	for i in range(array_to_convert.size()):
		colors.append(get_color_code(array_to_convert[i]))
	return colors
