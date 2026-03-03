extends Control

signal puzzle_solved()

@export var _level_name = "level_01"

@onready var puzzle_grid = $PuzzleGrid
@onready var panel_path_start = $PanelPathStart
@onready var panel_path_end = $PanelPathEnd
@onready var panel_rows = $PanelRows
@onready var panel_columns = $PanelColumns

func _ready() -> void:
	load_level(_level_name)

func load_level(level_name) -> void:
	var path = "res://levels/{level}.tres".format({"level" : level_name})
	var level = load(path)
	puzzle_grid.load_level(level)
	panel_path_start.generate_hud(level.rows, level.point_a)
	panel_path_end.generate_hud(level.columns, level.point_b)
	panel_rows.generate_hud(level.rows, level.row_clues)
	panel_columns.generate_hud(level.columns, level.col_clues)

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


func _on_puzzle_solved() -> void:
	puzzle_solved.emit()
