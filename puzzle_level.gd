class_name PuzzleLevel
extends Resource

## Grid dimensions


@export var row_clues: Array[int] = []
@export var col_clues: Array[int] = []

@export var columns: int = len(col_clues)
@export var rows: int = len(row_clues)

@export var point_a: int = 1 #vertical position
@export var point_b: int = 7 #horisontal position

## Pre-placed (locked) track cells. Array of Vector2i(col, row).
## These cells are always ON and cannot be toggled by the player.
@export var fixed_cells_pos: Array[Vector2i] = []
@export var fixed_tracks: Array[String] = []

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
