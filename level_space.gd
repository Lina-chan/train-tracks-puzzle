extends Control

@export var _level_name = "level_01"

func _ready() -> void:
	load_level(_level_name)

func load_level(level_name) -> void:
	var path = "res://levels/{level}.tres".format({"level" : level_name})
	var level = load(path)
	$PuzzleGrid.load_level(level)
	$PanelPathStart.generate_hud(level.rows, level.point_a)
	$PanelPathEnd.generate_hud(level.columns, level.point_b)
	$PanelRows.generate_hud(level.rows, level.row_clues)
	$PanelColumns.generate_hud(level.columns, level.col_clues)

# Undo button:
func _on_undo_pressed() -> void:
	$PuzzleGrid.undo()

# Reset button:
func _on_reset_pressed() -> void:
	$PuzzleGrid.reset_puzzle()

func _on_update_hud(row_counts, col_counts) -> void:
	# Update your row/col label colors here
	row_counts + col_counts
	pass
