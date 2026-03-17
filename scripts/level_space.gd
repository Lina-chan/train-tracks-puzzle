extends Control

signal puzzle_solved()
signal level_started()
signal level_progress_changed()

@export var _level_name : String
@export var _tile_size 	: int

@export var controls_state 		: ControlsState
@export var level_list 			: LevelList
@export var controls_visible 	: bool = true
@export var title_visible 		: bool = true
@export var tutorial_text 		: String


@onready var puzzle_grid		: PuzzleGrid 		= %PuzzleGrid
@onready var nine_patch_rect	: NinePatchRect 	= %NinePatchRect
@onready var panel_path_start	: Container 		= %PanelPathStart
@onready var panel_columns		: Container 		= %PanelColumns
@onready var panel_rows			: Container 		= %PanelRows
@onready var panel_path_end		: Container 		= %PanelPathEnd
@onready var title_box			: Container 		= %TitleBox
@onready var title				: Label 			= %Title
@onready var hint_box			: Container 		= %"Hint Box"
@onready var path_hint			: Label 			= %"Path hint"
@onready var grid_plus_panels	: Container 		= %GridPlusPanels
@onready var game_controls		: Container 		= %GameControls
@onready var cell_selector		: Control 			= %CellSelector
@onready var tutorial_box		: Container 		= %TutorialBox
@onready var tutorial_text_label: Label 			= %TutorialTextLabel


@onready var tile_size : int
@onready var level : PuzzleLevel
@onready var levels_dict : Dictionary = level_list.levels
var current_level_UID : String 

const PathHint = SolutionChecker.PathHint

const PathHintText : Dictionary = {
	PathHint.START					: "Connect A to B",
	PathHint.SEARCH					: "Searching for path from A to B ...",
	PathHint.ERROR_LEVEL			: "Level info error",
	PathHint.BROKEN_PATH			: "Path broken",
	PathHint.WIN					: "You did it!",
	PathHint.DISCONNECTED			: "Some tracks disconnected from path",
	PathHint.ERROR_CAME_FROM_EXIT	: "Broken af",
	PathHint.ERROR_OUT_OF_BOUNDS	: "Error - out of bounds",
	PathHint.ERROR_LOOP				: "Loop!"
}

func _ready() -> void:
	game_controls.load_new_state(controls_state)
	cell_selector.load_state(controls_state)
	if tutorial_text != '':
		tutorial_text_label.set_text(tutorial_text)
		tutorial_box.show()
	
	if controls_visible:
		game_controls.show()
	else:
		game_controls.hide()
	if title_visible:
		title_box.show()
	else:
		title_box.hide()
		
	if _level_name != "":
		var level_dict = level_list.levels
		if level_dict.is_empty():
			level_list.load_levels_from_folder()
			level_dict = level_list.levels
		var level_UID : String = level_dict.find_key(_level_name)
		load_level(level_UID)
	

func load_level(level_UID : String) -> void:
	current_level_UID = level_UID
	set_path_hint_text(PathHint.START)
	var level_path : String = ResourceManager.uid_to_path(level_UID)
	level = load(level_path)
	var level_name : String = level_list.levels[level_UID]
	var max_dim : int = max(level.columns, level.rows)
	if _tile_size == 0:
		match max_dim:
			4:
				tile_size = 120
			5:
				tile_size = 110
			6:
				tile_size = 100
			8:
				tile_size = 80
			10:
				tile_size = 60
			15:
				tile_size = 45
	else:
		tile_size = _tile_size
	
	panel_path_start.generate_hud(level.rows, level.point_a)
	panel_path_end.generate_hud(level.columns, level.point_b)
	panel_rows.generate_hud(level.rows, level.row_clues)
	panel_columns.generate_hud(level.columns, level.col_clues)
	resize_grid()
	puzzle_grid.load_level(level)
	title.set_text(level_name.to_upper())
	level_started.emit()

func resize_grid() -> void:
	grid_plus_panels.set_custom_minimum_size(Vector2((level.columns+2)*tile_size, (level.rows+2)*tile_size))
	grid_plus_panels.set_custom_minimum_size(Vector2((level.columns+2)*tile_size, (level.rows+2)*tile_size))
	puzzle_grid.set_custom_minimum_size(Vector2((level.columns)*tile_size, (level.rows)*tile_size))
	panel_rows.set_custom_minimum_size(Vector2(tile_size,(level.rows)*tile_size))
	panel_columns.set_custom_minimum_size(Vector2((level.columns)*tile_size,tile_size))
	panel_path_start.set_custom_minimum_size(Vector2(tile_size,(level.rows)*tile_size))
	panel_path_end.set_custom_minimum_size(Vector2((level.columns)*tile_size,tile_size))
	var controls = get_tree().get_nodes_in_group("OutsideGrid")
	for ctrl in controls:
		ctrl.set_size(Vector2(tile_size,tile_size))

func _on_undo_pressed() -> void:
	puzzle_grid.undo()

func _on_reset_pressed() -> void:
	puzzle_grid.reset_puzzle()

func _on_puzzle_solved() -> void:
	LevelProgress.add_level(current_level_UID)
	level_progress_changed.emit()
	puzzle_solved.emit()

func _on_not_empty_to_track_pressed() -> void:
	pass # Replace with function body

func _on_new_path_hint(hint: PathHint) -> void:
	set_path_hint_text(hint)

func set_path_hint_text(hint: PathHint) -> void:
	path_hint.set_text(PathHintText[hint])

func _on_main_next_level_pressed() -> void:
	var new_level_UID = level_list.get_next_level_UID(current_level_UID)
	load_level(new_level_UID)
	pass # Replace with function body.

func play_button_pressed() -> void:
	if current_level_UID == "":
		load_level(level_list.get_first_level_UID())
	else:
		_on_main_next_level_pressed()
