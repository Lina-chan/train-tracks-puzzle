extends Control

signal puzzle_solved()

@export var _level_name : String = "level_16"
@export var tile_size : int = 40

@onready var puzzle_grid: PuzzleGrid = $Container/Control/NinePatchRect/ARContainer/PuzzleGrid
@onready var nine_patch_rect: NinePatchRect = $Container/Control/NinePatchRect
@onready var panel_path_start = $Container/Control/PanelPathStart
@onready var panel_path_end = $Container/Control/PanelPathEnd
@onready var panel_rows = $Container/Control/PanelRows
@onready var panel_columns = $Container/Control/PanelColumns
@onready var title = $TitleBox/Title
@onready var grid_plus_panels = $Container/Control


func _ready() -> void:
	resize_grid()
	load_level(_level_name)

func load_level(level_name) -> void:
	var path = "res://levels/{level}.tres".format({"level" : level_name})
	var level = load(path)
	if level_name.rfind("tutorial") >1:
		$TitleBox.hide()
	#grid_plus_panels.set_custom_minimum_size(Vector2((level.rows+2)*tile_size, (level.columns+2)*tile_size))
	puzzle_grid.set_custom_minimum_size(Vector2((level.columns)*tile_size, (level.rows)*tile_size))
	nine_patch_rect.set_custom_minimum_size(Vector2((level.columns)*tile_size, (level.rows)*tile_size))
	panel_rows.set_custom_minimum_size(Vector2(tile_size,(level.rows)*tile_size))
	panel_columns.set_custom_minimum_size(Vector2((level.columns)*tile_size,tile_size))
	panel_path_start.generate_hud(level.rows, level.point_a)
	panel_path_end.generate_hud(level.columns, level.point_b)
	panel_rows.generate_hud(level.rows, level.row_clues)
	panel_columns.generate_hud(level.columns, level.col_clues)
	puzzle_grid.load_level(level)
	title.set_text(level_name.to_upper())

# Undo button:
func _on_undo_pressed() -> void:
	puzzle_grid.undo()

# Reset button:
func _on_reset_pressed() -> void:
	puzzle_grid.reset_puzzle()

#func _on_update_hud(row_counts, col_counts) -> void:
	## Update your row/col label colors here
	#row_counts + col_counts
	#pass

func resize_grid() -> void:
	var controls = get_tree().get_nodes_in_group("OutsideGrid")
	for ctrl in controls:
		ctrl.set_custom_minimum_size(Vector2(tile_size,tile_size))


func _on_puzzle_solved() -> void:
	puzzle_solved.emit()
