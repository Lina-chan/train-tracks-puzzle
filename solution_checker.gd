class_name SolutionChecker
extends Node

@onready var states_component: States = $States
@export var puzzle_grid: PuzzleGrid
@export var current_level: PuzzleLevel

var row_colors	:	Array[String] = []
var col_colors	:	Array[String] = []

var all_columns	:	bool = 0
var all_rows 	:	bool = 0

# Direction indices used throughout this system
enum Dir { UP = 0, RIGHT = 1, DOWN = 2, LEFT = 3 }

const DIR_OFFSET := {
	Dir.UP:		Vector2i( 0, -1),
	Dir.RIGHT:  Vector2i( 1,  0),
	Dir.DOWN: 	Vector2i( 0,  1),
	Dir.LEFT:   Vector2i(-1,  0),
	}

var SOCKETS: Dictionary = {
	states_component.TrackState.NA:	[false, false, false, false],
	states_component.TrackState.MH:	[false, true,  false, true ],
	states_component.TrackState.MV:	[true,  false, true,  false],
	states_component.TrackState.RU:	[true,  true,  false, false],
	states_component.TrackState.LU:	[true,  false, false, true ],
	states_component.TrackState.RD:	[false, true,  true,  false],
	states_component.TrackState.LD:	[false, false, true,  true ],
}

const OPPOSITE: Dictionary = {
	Dir.UP:		Dir.DOWN,
	Dir.RIGHT:	Dir.LEFT,
	Dir.DOWN:	Dir.UP,
	Dir.LEFT:	Dir.RIGHT,
}

func _ready() -> void:
	var parent = get_parent()
	if not puzzle_grid is PuzzleGrid:
		pass
	else:
		puzzle_grid = parent

func sum(arr:Array):
	var result = 0
	for i in arr:
		result+=i
	return result

func get_row_constraints() -> Array[String]:
	current_level = puzzle_grid.current_level
	row_colors.clear()
	row_colors.resize(current_level.rows)
	var total: int = 0
	for row in range(current_level.rows):
		var tracks	: int = 0
		var nulls	: int = 0
		var not_nulls : int = 0
		for col in range(current_level.columns):
			var pos: Vector2i = Vector2i(col, row)
			match puzzle_grid.get_cell(pos).current_state:
				states_component.TileState.TRACK:
					tracks += 1
				states_component.TileState.EMPTY:
					nulls += 1
				states_component.TileState.NOT_EMPTY:
					not_nulls += 1
		if  tracks > current_level.row_clues[row]:  #TODO - correct logic
			row_colors[row] = ("red")
		else:
			if tracks == current_level.row_clues[row]:
				row_colors[row] = ("green")
				total += 1
			else:
				row_colors[row] = ("300521")
		all_rows = total == current_level.rows
	return row_colors

func get_col_constraints() -> Array[String]:
	current_level = puzzle_grid.current_level
	col_colors.clear()
	col_colors.resize(current_level.columns)
	var total: int = 0
	for col in range(current_level.columns):
		var tracks	: int = 0
		var nulls	: int = 0
		var not_nulls : int = 0
		for row in range(current_level.rows):
			var pos : Vector2i = Vector2i(col, row)
			match puzzle_grid.get_cell(pos).current_state:
				states_component.TileState.TRACK:
					tracks += 1
				states_component.TileState.EMPTY:
					nulls += 1
				states_component.TileState.NOT_EMPTY:
					not_nulls += 1
		if  tracks > current_level.col_clues[col]: #TODO - correct logic
			col_colors[col] = ("red")
		else:
			if tracks == current_level.col_clues[col]:
				col_colors[col] = ("green")
				total += 1
			else:
				col_colors[col] = ("300521")
		all_columns = total == current_level.columns
	return col_colors

func can_connect(tile_a: GridCell, dir: Dir, tile_b: GridCell) -> bool:
	if tile_a != null and tile_b != null:
		var socket_a: bool = SOCKETS[tile_a.current_track][dir]
		var socket_b: bool = SOCKETS[tile_b.current_track][OPPOSITE[dir]]
		return socket_a and socket_b
	else:
		return false
	

func constraints_satisfied() -> bool:
	get_row_constraints()
	get_col_constraints()
	return all_columns and all_rows


func check_solution() -> bool:
	return constraints_satisfied() and path_exists()

func connection_dirs(tile: int) -> Array[int]:
	var result: Array[int] = []
	for dir in Dir.values():
		if SOCKETS[tile][dir]:
			result.append(dir)
	return result

func exit_dir(tile: int, incoming_dir: Dir) -> int:
	# The side we entered through is the OPPOSITE of our travel direction
	var entry_side: Dir = incoming_dir
	# Find the exit: the one connected socket that isn't the entry side
	for dir in Dir.values():
		if dir == entry_side:
			continue
		if SOCKETS[tile][dir]:
			return dir
	return -1

func path_exists() -> bool:
	print("Start path check")
	print("start: ", current_level.start,", goal: ", current_level.goal )
	if not puzzle_grid.cell_is_track(current_level.start) or not puzzle_grid.cell_is_track(current_level.goal):
		print("Start and goal not tracks")
		return false
	var came_from: Dir = Dir.LEFT
	var current: Vector2i = current_level.start
	var visited: Array[Vector2i] = []
	visited.clear()
	while true:
		if not puzzle_grid.cell_is_track(current):
			print("Not on track")
			return false
		visited.append(current)
		if current == current_level.goal:
			print("Goal reached")
			if len(visited) == sum(current_level.col_clues):
				return true
		var tile: GridCell = puzzle_grid.get_cell(current)
		var exit: int = exit_dir(tile.current_track, came_from)
		if exit == came_from:
			print("Connect to start")
			return false
		if exit == -1:
			print("Dead end") 
		var next_pos : Vector2i = current + DIR_OFFSET[exit]
		var next_tile : GridCell = puzzle_grid.get_cell(next_pos)
		if not can_connect(tile, exit, next_tile):
			print("Path broken")
			return false
		if not puzzle_grid.in_bounds(next_pos):
			print("Out of bounds")
			return false  
		if next_pos in visited:
			print(current, next_pos)
			print("Loop!")
			return false  
		came_from = OPPOSITE[exit]
		current = next_pos
	return false
