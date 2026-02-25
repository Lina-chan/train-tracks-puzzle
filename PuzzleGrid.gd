## PuzzleGrid.gd
## The central puzzle controller.
##
class_name PuzzleGrid
extends Container

# ── Signals ──────────────────────────────────────────────────────────────────

## Fired when the puzzle is correctly solved.
signal puzzle_solved

## Fired after every cell toggle. Provides current row/col fill counts so your
## HUD can highlight satisfied / over-filled clues in real time.
## row_counts: Array[int]  — tracks per row (top → bottom)
## col_counts: Array[int]  — tracks per column (left → right)
signal constraints_updated(row_counts: Array[int], col_counts: Array[int])

# ── Exports ───────────────────────────────────────────────────────────────────

## PackedScene with GridCell.gd at its root.
@export var cell_scene: PackedScene

## The GridContainer (or other Container) that cells are added to.
@export var container: Container

# ── State ─────────────────────────────────────────────────────────────────────

@export var _level: PuzzleLevel
var _cells: Array = []          # 2-D: _cells[col][row] → GridCell
var _undo_stack: Array = []     # each entry: Array[Vector2i] of toggled positions


# ── Public API ────────────────────────────────────────────────────────────────

## Load and display a new puzzle level. Clears whatever was showing before.
func load_level(level: PuzzleLevel) -> void:
	#assert(level.validate(), "Invalid PuzzleLevel resource.")
	_level = level
	_undo_stack.clear()
	_build_grid()
	#_emit_constraints()


## Undo the last player move (does nothing if there's nothing to undo).
func undo() -> void:
	if _undo_stack.is_empty():
		return
	var last_move: Array = _undo_stack.pop_back()
	for pos in last_move:
		var cell: GridCell = _get_cell(pos.x, pos.y)
		cell.set_track_silent()
	#TODO make undo work
	#_emit_constraints()


## Reset all cells to level start.
func reset_puzzle() -> void:
	load_level(_level)

### Returns true if the current board state satisfies all constraints AND
### there is a continuous path of track cells from A to B.
#func check_solution() -> bool:
	#return _constraints_satisfied() and _path_exists()


# ── Grid construction ─────────────────────────────────────────────────────────

func _build_grid() -> void:
	# Clear old cells
	for child in container.get_children():
		child.queue_free()
	_cells.clear()

	# GridContainer needs column count set
	if container is GridContainer:
		container.columns = _level.columns

	# Allocate 2-D array
	_cells.resize(_level.columns)
	for col in range(_level.columns):
		_cells[col] = []
		_cells[col].resize(_level.rows)

	var fixed_set: Dictionary = {}
	for pos in _level.fixed_cells:
		fixed_set[pos] = true

	for row in range(_level.rows):
		for col in range(_level.columns):
			var cell: GridCell = cell_scene.instantiate()
			container.add_child(cell)
			var pos := Vector2i(col, row)
			var locked: bool = fixed_set.has(pos)
			cell.setup(pos, locked, 0)
			cell.cell_toggled.connect(_on_cell_toggled)
			_cells[col][row] = cell


# ── Event handling ────────────────────────────────────────────────────────────

func _on_cell_toggled(cell: GridCell, _is_on: bool) -> void:
	# Record this toggle for undo
	_undo_stack.push_back([cell.grid_pos])
	# _emit_constraints()
	#if check_solution():
	#	puzzle_solved.emit()

func _get_cell(col: int, row: int) -> GridCell:
	return _cells[col][row]

# ── Constraint helpers ────────────────────────────────────────────────────────

#func _get_row_counts() -> Array[int]:
	#var counts: Array[int] = []
	#counts.resize(_level.rows)
	#for row in range(_level.rows):
		#var n := 0
		#for col in range(_level.columns):
			#if _cells[col][row].is_track:
				#n += 1
		#counts[row] = n
	#return counts


#func _get_col_counts() -> Array[int]:
	#var counts: Array[int] = []
	#counts.resize(_level.columns)
	#for col in range(_level.columns):
		#var n := 0
		#for row in range(_level.rows):
			#if _cells[col][row].is_track:
				#n += 1
		#counts[col] = n
	#return counts


#func _constraints_satisfied() -> bool:
	#var row_counts := _get_row_counts()
	#var col_counts := _get_col_counts()
	#for row in range(_level.rows):
		#if row_counts[row] != _level.row_clues[row]:
			#return false
	#for col in range(_level.columns):
		#if col_counts[col] != _level.col_clues[col]:
			#return false
	#return true


#func _emit_constraints() -> void:
	#constraints_updated.emit(_get_row_counts(), _get_col_counts())


## ── Path validation (BFS flood-fill) ─────────────────────────────────────────
#
### Returns true if there is a connected path of track cells from point_a to
### point_b. Diagonal connections are NOT allowed (tracks are orthogonal).
#func _path_exists() -> bool:
	#var start := PuzzleLevel.edge_point_to_cell(
		#_level.point_a, _level.columns, _level.rows)
	#var goal  := PuzzleLevel.edge_point_to_cell(
		#_level.point_b, _level.columns, _level.rows)
#
	#if not _cell_is_track(start) or not _cell_is_track(goal):
		#return false
#
	## BFS
	#var visited := {}
	#var queue: Array[Vector2i] = [start]
	#visited[start] = true
#
	#const DIRS := [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]
#
	#while not queue.is_empty():
		#var current: Vector2i = queue.pop_front()
		#if current == goal:
			#return true
		#for d in DIRS:
			#var neighbour: Vector2i = current + d
			#if _in_bounds(neighbour) and not visited.has(neighbour) and _cell_is_track(neighbour):
				#visited[neighbour] = true
				#queue.push_back(neighbour)
#
	#return false
#
#
#func _cell_is_track(pos: Vector2i) -> bool:
	#if not _in_bounds(pos):
		#return false
	#return _cells[pos.x][pos.y].is_track
#
#
#func _in_bounds(pos: Vector2i) -> bool:
	#return pos.x >= 0 and pos.x < _level.columns and pos.y >= 0 and pos.y < _level.rows
