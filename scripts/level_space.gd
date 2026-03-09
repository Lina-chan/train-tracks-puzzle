extends Control

signal puzzle_solved()

@export var _level_name : String
@export var tile_size : int = 40
@export var controls_state : ControlsState
@export var level_list : LevelList

@onready var level : PuzzleLevel
@onready var levels_dict : Dictionary = level_list.load()
@onready var puzzle_grid: PuzzleGrid = $Container/Control/NinePatchRect/ARContainer/PuzzleGrid
@onready var nine_patch_rect: NinePatchRect = $Container/Control/NinePatchRect
@onready var panel_path_start = $Container/Control/PanelPathStart
@onready var panel_path_end = $Container/Control/PanelPathEnd
@onready var panel_rows = $Container/Control/PanelRows
@onready var panel_columns = $Container/Control/PanelColumns
@onready var title = $TitleBox/Title
@onready var grid_plus_panels = $Container/Control
@onready var cell_selector: Control = $CellSelector
@onready var hint_box: MarginContainer = $"Hint Box"
@onready var path_hint: Label = $"Hint Box/Path hint"

func _ready() -> void:
	cell_selector.controls_state = controls_state
	cell_selector.load_state()
	
	if _level_name != "":
		load_level(_level_name)

func load_level(level_name) -> void:
	var path = levels_dict[level_name]
	level = load(path)
	hint_box.hide()
	if path.rfind("tutorial") >1:
		$TitleBox.hide()
	if max(level.columns, level.rows) <= 10:
		tile_size = 80
	else:
		tile_size = 40
	resize_grid()
	panel_path_start.generate_hud(level.rows, level.point_a)
	panel_path_end.generate_hud(level.columns, level.point_b)
	panel_rows.generate_hud(level.rows, level.row_clues)
	panel_columns.generate_hud(level.columns, level.col_clues)
	puzzle_grid.load_level(level)
	puzzle_grid.tile_size = tile_size
	title.set_text(level_name.to_upper())

func resize_grid() -> void:
	puzzle_grid.set_custom_minimum_size(Vector2((level.columns)*tile_size, (level.rows)*tile_size))
	nine_patch_rect.set_custom_minimum_size(Vector2((level.columns)*tile_size, (level.rows)*tile_size))
	panel_rows.set_custom_minimum_size(Vector2(tile_size,(level.rows)*tile_size))
	panel_columns.set_custom_minimum_size(Vector2((level.columns)*tile_size,tile_size))
	var controls = get_tree().get_nodes_in_group("OutsideGrid")
	for ctrl in controls:
		ctrl.set_custom_minimum_size(Vector2(tile_size,tile_size))

func _on_undo_pressed() -> void:
	puzzle_grid.undo()

func _on_reset_pressed() -> void:
	puzzle_grid.reset_puzzle()

func _on_puzzle_solved() -> void:
	hint_box.hide()
	puzzle_solved.emit()

func _on_not_empty_to_track_pressed() -> void:
	pass # Replace with function body.
