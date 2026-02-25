## PuzzleLevel.gd
## A Resource that defines a single puzzle level.
## Create instances of this in the Godot editor or via code and pass to PuzzleGrid.
class_name PuzzleLevel
extends Resource

## Grid dimensions
@export var columns: int = 8
@export var rows: int = 8

## Clue numbers shown beside each row (top to bottom).
## Must have exactly `rows` entries.
@export var row_clues: Array[int] = []

## Clue numbers shown above each column (left to right).
## Must have exactly `columns` entries.
@export var col_clues: Array[int] = []

## Entry point A — given as Vector2i(col, row).
## Use col = -1 for left edge, col = columns for right edge,
## row = -1 for top edge, row = rows for bottom edge.
@export var point_a: Vector2i = Vector2i(0, -1)

## Exit point B — same coordinate convention as point_a.
@export var point_b: Vector2i = Vector2i(5, 6)

## Pre-placed (locked) track cells. Array of Vector2i(col, row).
## These cells are always ON and cannot be toggled by the player.
@export var fixed_cells: Array[Vector2i] = []


## Validates that the level definition is internally consistent.
func validate() -> bool:
	if row_clues.size() != rows:
		push_error("PuzzleLevel: row_clues count (%d) != rows (%d)" % [row_clues.size(), rows])
		return false
	if col_clues.size() != columns:
		push_error("PuzzleLevel: col_clues count (%d) != columns (%d)" % [col_clues.size(), columns])
		return false
	return true


## Returns the grid cell (Vector2i) that point_a or point_b enters from.
## For example, a point on the top edge (row = -1) enters cell (col, 0).
static func edge_point_to_cell(point: Vector2i, cols: int, rows_count: int) -> Vector2i:
	if point.y == -1:
		return Vector2i(point.x, 0)
	if point.y == rows_count:
		return Vector2i(point.x, rows_count - 1)
	if point.x == -1:
		return Vector2i(0, point.y)
	if point.x == cols:
		return Vector2i(cols - 1, point.y)
	# Already inside grid
	return point
