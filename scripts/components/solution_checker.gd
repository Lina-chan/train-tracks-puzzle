class_name SolutionChecker
extends States

enum PathHint {START, SEARCH, BROKEN_PATH,  WIN, DISCONNECTED,  ERROR_LEVEL, ERROR_CAME_FROM_EXIT, ERROR_OUT_OF_BOUNDS, ERROR_LOOP}

enum ConstraintDir {COLUMNS, ROWS}

const ConstraintColorName = ColorSelection.ConstraintColorName

static func get_row_constraints(ncolumns :int, nrows :int, row_clues : Array[int], cell_states:Array) -> Array:
	return get_constraints(ConstraintDir.ROWS, nrows, ncolumns, row_clues, cell_states)
	
static func get_col_constraints(nrows:int, ncolumns:int, col_clues : Array[int], cell_states:Array) -> Array:
	return get_constraints(ConstraintDir.COLUMNS, ncolumns, nrows, col_clues, cell_states)

static func get_all_constraints(nrows:int, ncolumns:int, col_clues : Array[int], row_clues : Array[int], cell_states:Array) -> Array:
	var cols : Array = get_constraints(ConstraintDir.COLUMNS, ncolumns, nrows, col_clues, cell_states)
	var rows : Array = get_constraints(ConstraintDir.ROWS, nrows, ncolumns, row_clues, cell_states)
	var all_correct : bool = (cols[1] == true) and (rows[1] == true)
	return [cols[0], rows[0], all_correct]

static func get_constraints(dir:ConstraintDir, main_direction_len:int, other_direction_len:int, clues:Array[int], cell_states:Array) -> Array:
	var constraints = []
	constraints.resize(main_direction_len)
	var total: int = 0
	for row in range(main_direction_len):
		var tracks		: int = 0
		var not_empty	: int = 0
		var nulls		: int = 0
		for col in range(other_direction_len):
			var state = TrackState.NA
			if dir == ConstraintDir.ROWS:
				state = cell_states[col][row]
			else:
				state = cell_states[row][col]
			match state:
				TileState.TRACK:
					tracks += 1
					not_empty +=1
				TileState.INVALID:
					nulls += 1
				TileState.NOT_EMPTY:
					not_empty +=1
		constraints[row] = ConstraintColorName.NEUTRAL #Will get overwritten if any of the following cases are true
		if (not_empty > clues[row]) \
			or (nulls > main_direction_len - clues[row]): 
			constraints[row] = ConstraintColorName.BAD
		if not_empty == clues[row]:
			constraints[row] = ConstraintColorName.ALMOST_GOOD
		if tracks == clues[row] and tracks == not_empty:
			constraints[row] = ConstraintColorName.GOOD
			total += 1
	return [constraints, total == main_direction_len]

static func can_connect(tile_a: GridCell, dir: Dir, tile_b: GridCell) -> bool: #TODO - maybe check only one tile
	if tile_a != null and tile_b != null:
		var socket_a: bool = SOCKETS[tile_a.current_track][dir]
		var socket_b: bool = SOCKETS[tile_b.current_track][OPPOSITE[dir]]
		return socket_a and socket_b
	else:
		return false


static func constraints_satisfied(row_constraints : Array[ConstraintColorName], col_constraints: Array[ConstraintColorName]) -> bool:
	var all_rows	:	bool	= row_constraints.all(constraint_satisfied)
	var all_columns :	bool	= col_constraints.all(constraint_satisfied)
	return all_columns and all_rows

static func constraint_satisfied(constraint : ConstraintColorName):
	return constraint == ConstraintColorName.GOOD


static func connection_dirs(tile: int) -> Array[int]:
	var result: Array[int] = []
	for dir in Dir.values():
		if SOCKETS[tile][dir]:
			result.append(dir)
	return result

static func exit_dir(tile: int, incoming_dir: Dir) -> int:
	var entry_side: Dir = incoming_dir
	# Find the exit: the one connected socket that isn't the entry side
	for dir in Dir.values():
		if dir == entry_side:
			continue
		if SOCKETS[tile][dir]:
			return dir
	return -1

static func path_exists(hint : PathHint) ->bool:
	return hint == PathHint.WIN

static func search_for_path(start:Vector2i, goal:Vector2i, cells:Array, col_clues:Array) -> PathHint:
	print("start: ", start,", goal: ", goal )
	var start_is_track : bool = PuzzleGrid.get_cell_from_array(start, cells).is_track
	var goal_is_track : bool = PuzzleGrid.get_cell_from_array(goal, cells).is_track
	if not start_is_track or not goal_is_track:
		return PathHint.ERROR_LEVEL
	var came_from: Dir = Dir.LEFT
	var current: Vector2i = start
	var visited: Array[Vector2i] = []
	visited.clear()
	while true:
		var tile: GridCell = PuzzleGrid.get_cell_from_array(current, cells)
		if not tile.is_track:
			return PathHint.BROKEN_PATH
		visited.append(current)
		if current == goal:
			if len(visited) == sum(col_clues):
				return PathHint.WIN
			else: return PathHint.DISCONNECTED
		var exit: int = exit_dir(tile.current_track, came_from)
		if exit == came_from:
			return PathHint.ERROR_CAME_FROM_EXIT
		if exit == -1:
			return PathHint.BROKEN_PATH
		var next_pos : Vector2i = current + DIR_OFFSET[exit]
		var next_tile : GridCell = PuzzleGrid.get_cell_from_array(next_pos, cells)
		if not can_connect(tile, exit, next_tile):
			return PathHint.BROKEN_PATH
		if not PuzzleGrid.in_array_bounds(next_pos, cells):
			return PathHint.ERROR_OUT_OF_BOUNDS  
		if next_pos in visited:
			return PathHint.ERROR_LOOP  
		came_from = OPPOSITE[exit]
		current = next_pos
	return PathHint.ERROR_OUT_OF_BOUNDS 

static func sum(arr:Array):
	var result = 0
	for i in arr:
		result+=i
	return result
