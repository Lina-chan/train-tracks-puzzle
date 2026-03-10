extends Control

signal puzzle_solved()

@export var _level_name : String
@export var tile_size : int
@export var controls_state : ControlsState
@export var level_list : LevelList
@export var controls_visible : bool = true
@export var title_visible : bool = true

@export_subgroup("Nodes")
@export var puzzle_grid: PuzzleGrid
@export var nine_patch_rect: Control
@export var panel_path_start : Control
@export var panel_path_end : Control
@export var panel_rows : Control
@export var panel_columns : Control
@export var title_box : Control
@export var title : Label
@export var grid_plus_panels : Control
@export var cell_selector : Control
@export var hint_box : Control
@export var path_hint : Label
@export var game_controls: Control

@onready var level : PuzzleLevel
@onready var levels_dict : Dictionary = level_list.load()


func _ready() -> void:
	game_controls.load_new_state(controls_state)
	cell_selector.load_state(controls_state)
	
	if controls_visible:
		game_controls.show()
	else:
		game_controls.hide()
	if title_visible:
		title_box.show()
	else:
		title_box.hide()
		
	if _level_name != "":
		load_level(_level_name)
	

func load_level(level_name) -> void:
	var path = levels_dict[level_name]
	level = load(path)
	if tile_size == 0:
		if max(level.columns, level.rows) <= 10:
			tile_size = 60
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
	puzzle_solved.emit()

func _on_not_empty_to_track_pressed() -> void:
	pass # Replace with function body.
