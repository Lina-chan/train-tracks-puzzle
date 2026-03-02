extends GridContainer

#signal puzzle_solved
signal constraints_updated(row_counts: Array[int], col_counts: Array[int])

var cell_scene : PackedScene = load("res://grid_cell.tscn")

@export var current_level: PuzzleLevel
var cells: Array[Array] = []          		# 2-D: cells[col][row] → GridCell
var undo_stack: Array[Dictionary] = []     	# each entry: Dictionary of toggled positions

var ncols: int = 0
var nrows: int = 0

var row_clues	:	Array[int] = []
var col_clues	:	Array[int] = []
var row_counts	:	Array[Dictionary] = []
var col_counts	:	Array[Dictionary] = []
var row_colors	:	Array[String] = []
var col_colors	:	Array[String] = []
var all_columns	:	bool = 0
var all_rows 	:	bool = 0

# Tile type enum
enum TileType {
	EMPTY,
	MIDDLE_H,		# ── left <-> right
	MIDDLE_V,		# │  top  <-> bottom
	RIGHT_UP,		# ╰  top  <-> right
	LEFT_UP,		# ╯  top  <-> left
	RIGHT_DOWN,		# ╭  bottom <-> right
	LEFT_DOWN,		# ╮  bottom <-> left
}

# Direction indices used throughout this system
enum Dir { UP = 0, RIGHT = 1, DOWN = 2, LEFT = 3 }

# Socket values: true = rail present on this side, false = no rail
# sockets[TileType][Dir] -> bool
const SOCKETS: Dictionary = {
	TileType.EMPTY:      	[false, false, false, false],
	TileType.MIDDLE_H: 		[false, true,  false, true ],
	TileType.MIDDLE_V:   	[true,  false, true,  false],
	TileType.RIGHT_UP:   	[true,  true,  false, false],
	TileType.LEFT_UP:   	[true,  false, false, true ],
	TileType.RIGHT_DOWN:   	[false, true,  true,  false],
	TileType.LEFT_DOWN:   	[false, false, true,  true ],
}

# Opposite direction lookup (used to find the socket that must match)
const OPPOSITE: Dictionary = {
	Dir.UP:    	Dir.DOWN,
	Dir.RIGHT:	Dir.LEFT,
	Dir.DOWN:	Dir.UP,
	Dir.LEFT:	Dir.RIGHT,
}

func _ready() -> void:
	pass

## Load and display a new puzzle level. Clears whatever was showing before.
func load_level(level: PuzzleLevel) -> void:
	#assert(level.validate(), "Invalid PuzzleLevel resource.")
	current_level = level
	ncols = current_level.columns
	nrows = current_level.rows
	col_colors.resize(current_level.rows)
	row_colors.resize(current_level.rows)
	col_clues = current_level.col_clues
	row_clues = current_level.row_clues
	undo_stack.clear()
	build_grid()
	constraints_updated.emit(get_row_constraints(),get_col_constraints())

## Reset all cells to level start.
func reset_puzzle() -> void:
	load_level(current_level)

func build_grid() -> void:
	for child in self.get_children():
		child.queue_free()
	cells.clear()
	self.columns = ncols
	# Allocate 2-D array
	cells.resize(ncols)
	
	for col in range(ncols):
		cells[col] = []
		cells[col].resize(nrows)

	var fixed_set: Dictionary = {}
	for i in range(len(current_level.fixed_cells_pos)):
		fixed_set.get_or_add(current_level.fixed_cells_pos[i], current_level.fixed_tracks[i])
	for row in range(nrows):
		for col in range(ncols):
			var cell: GridCell = cell_scene.instantiate()
			cell.cell_toggled.connect(_on_cell_toggled)
			cell.cell_changed.connect(_on_cell_changed)
			var pos := Vector2i(col, row)
			var locked: bool = fixed_set.has(pos)
			if locked:
				cell.setup(pos, locked, fixed_set.get_or_add(pos))
			else:
				cell.setup(pos, locked)
			self.add_child(cell)
			cells[col][row] = cell

func _on_cell_toggled(cell: GridCell):
	# Record this toggle for undo
	var last_move = { 
		"pos"  : cell.grid_pos,
		"current_state" : cell.current_state,
		"current_track" : cell.current_track
	}
	undo_stack.push_back(last_move)

func get_cell(col: int, row: int) -> GridCell:
	return cells[col][row]

## Undo the last player move (does nothing if there's nothing to undo).
func undo() -> void:
	if undo_stack.is_empty():
		return
	var last_move: Dictionary = undo_stack.pop_back()
	#print("\n new undo")
	#print("undo stack ", undo_stack)
	#print("undo target ",last_move["pos"], ", state ", last_move["current_state"], ", track ", last_move["current_track"])
	var cell: GridCell = get_cell(last_move["pos"][0],last_move["pos"][1])
	#print("during undo ",cell.grid_pos, ", state ",  cell.current_state, ", track ", cell.current_state)
	cell.current_state = last_move["current_state"]
	cell.current_track = last_move["current_track"]
	cell.refresh_visual()
	#print("after undo ",cell.grid_pos, ", state ",  cell.current_state, ", track ", cell.current_state)
	constraints_updated.emit(get_row_constraints(),get_col_constraints()) #TODO verify what this line does
	_on_cell_changed(last_move["pos"])

func _on_cell_changed(_pos) -> void:
	constraints_updated.emit(get_row_constraints(),get_col_constraints())
	if all_columns and all_rows:
		print("Done!")
	#if check_solution():
	#	puzzle_solved.emit()
	pass

func get_row_constraints() -> Array[String]:
	var total: int = 0
	for row in range(nrows):
		var tracks	: int = 0
		var nulls	: int = 0
		for col in range(ncols):
			match cells[col][row].is_track :
				1:
					tracks += 1
				-1:
					nulls += 1
		if  tracks > row_clues[row]: #TODO - correct logic
			row_colors[row] = ("red")
		else:
			if tracks == row_clues[row]:
				row_colors[row] = ("green")
				total += 1
			else:
				row_colors[row] = ("300521")
		all_rows = total == nrows
	return row_colors

func get_col_constraints() -> Array[String]:
	var total: int = 0
	for col in range(ncols):
		var tracks	: int = 0
		var nulls	: int = 0
		for row in range(nrows):
			match cells[col][row].is_track :
				1:
					tracks += 1
				-1:
					nulls += 1
		if  tracks > col_clues[col]: #TODO - correct logic
			col_colors[col] = ("red")
		else:
			if tracks == col_clues[col]:
				col_colors[col] = ("green")
				total += 1
			else:
				col_colors[col] = ("300521")
		all_columns = total == ncols
	return col_colors

func can_connect(tile_a: TileType, dir: int, tile_b: TileType) -> bool:
	var socket_a: bool = SOCKETS[tile_a][dir]
	var socket_b: bool = SOCKETS[tile_b][OPPOSITE[dir]]
	return socket_a == socket_b
	

#func _constraints_satisfied() -> bool:
	#var row_counts := _get_row_counts()
	#var col_counts := _get_col_counts()
	#for row in range(current_level.rows):
		#if row_counts[row] != current_level.row_clues[row]:
			#return false
	#for col in range(current_level.columns):
		#if col_counts[col] != current_level.col_clues[col]:
			#return false
	#return true

### Returns true if the current board state satisfies all constraints AND
### there is a continuous path of track cells from A to B.
#func check_solution() -> bool:
	#return _constraints_satisfied() and _path_exists()

## ── Path validation (BFS flood-fill) ─────────────────────────────────────────
#
### Returns true if there is a connected path of track cells from point_a to
### point_b. Diagonal connections are NOT allowed (tracks are orthogonal).
#func _path_exists() -> bool:
	#var start := PuzzleLevel.edge_point_to_cell(
		#current_level.point_a, current_level.columns, current_level.rows)
	#var goal  := PuzzleLevel.edge_point_to_cell(
		#current_level.point_b, current_level.columns, current_level.rows)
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
	#return cells[pos.x][pos.y].is_track
#
#
#func _in_bounds(pos: Vector2i) -> bool:
	#return pos.x >= 0 and pos.x < current_level.columns and pos.y >= 0 and pos.y < current_level.rows


#func _on_constraints_updated(row_counts: Array[int], col_counts: Array[int]) -> void:
	#pass # Replace with function body.
