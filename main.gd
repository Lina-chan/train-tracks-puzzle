extends Node

@onready var grid: PuzzleGrid = $PuzzleGrid

func _ready() -> void:
	var level = preload("res://levels/level_02.tres")
	grid.puzzle_solved.connect(_on_win)
	grid.constraints_updated.connect(_on_update_hud)
	grid.load_level(level)

func _on_win() -> void:
	$WinScreen.show()

func _on_update_hud(row_counts, col_counts) -> void:
	# Update your row/col label colors here
	pass

# Undo button:
func _on_undo_pressed() -> void:
	grid.undo()

# Reset button:
func _on_reset_pressed() -> void:
	grid.reset_puzzle()
