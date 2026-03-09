extends Control

signal puzzle_solved()

@export var _level_name : String = "level_16"
@export var tile_size : int = 40
@export var controls_state : ControlsState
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
	resize_grid()
	cell_selector.controls_state = controls_state
	cell_selector.load_state()
	load_level(_level_name)

func load_level(level_name) -> void:
	var path = "res://levels/{level}.tres".format({"level" : level_name})
	var level = load(path)
	hint_box.hide()
	if level_name.rfind("tutorial") >1:
		$TitleBox.hide()
	puzzle_grid.set_custom_minimum_size(Vector2((level.columns)*tile_size, (level.rows)*tile_size))
	nine_patch_rect.set_custom_minimum_size(Vector2((level.columns)*tile_size, (level.rows)*tile_size))
	panel_rows.set_custom_minimum_size(Vector2(tile_size,(level.rows)*tile_size))
	panel_columns.set_custom_minimum_size(Vector2((level.columns)*tile_size,tile_size))
	panel_path_start.generate_hud(level.rows, level.point_a)
	panel_path_end.generate_hud(level.columns, level.point_b)
	panel_rows.generate_hud(level.rows, level.row_clues)
	panel_columns.generate_hud(level.columns, level.col_clues)
	puzzle_grid.load_level(level)
	puzzle_grid.tile_size = tile_size
	title.set_text(level_name.to_upper())

func resize_grid() -> void:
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
