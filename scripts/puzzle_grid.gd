class_name PuzzleGrid
extends GridContainer

signal constraints_updated(row_colors: Array[String], col_colors: Array[String])
signal puzzle_solved()

@export var cell_scene : PackedScene
@export var current_level: PuzzleLevel
@onready var solution_checker: SolutionChecker = $SolutionChecker
@export var states_component: States
@export var tile_size : int = 20

var cells: Array[Array] = [] 
var undo_stack: Array[Dictionary] = [] 

var ncols: int = 0
var nrows: int = 0

func _ready() -> void:
	load_level(current_level)
	pass

func load_level(level: PuzzleLevel) -> void:
	#assert(level.validate(), "Invalid PuzzleLevel resource.")
	current_level = level
	ncols = current_level.columns
	nrows = current_level.rows
	undo_stack.clear()
	build_grid()
	constraints_updated.emit(solution_checker.get_row_constraints(),solution_checker.get_col_constraints())

func reset_puzzle() -> void:
	undo_stack.clear()
	build_grid()
	constraints_updated.emit(solution_checker.get_row_constraints(),solution_checker.get_col_constraints())

func build_grid() -> void:
	for child in self.get_children():
		if child is GridCell:
			child.queue_free()
	cells.clear()
	self.columns = ncols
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
			cell.cell_toggled.connect(on_cell_toggled)
			cell.cell_changed.connect(on_cell_changed)
			var pos := Vector2i(col, row)
			var locked: bool = fixed_set.has(pos)
			if locked:
				cell.setup(pos, locked, fixed_set.get_or_add(pos))
			else:
				cell.setup(pos, locked, int(states_component.TrackState.NA))
			self.add_child(cell)
			cells[col][row] = cell

func on_cell_toggled(cell: GridCell):
	# Record this toggle for undo
	var last_move = { 
		"pos"  : cell.grid_pos,
		"current_state" : cell.current_state,
		"current_track" : cell.current_track
	}
	undo_stack.push_back(last_move)

func on_cell_changed(_pos) -> void:
	constraints_updated.emit(solution_checker.get_row_constraints(),solution_checker.get_col_constraints())
	if solution_checker.constraints_satisfied():
		if solution_checker.check_solution():
			for child in self.get_children():
				if child is GridCell:
					child.is_locked = 1
			puzzle_solved.emit()
	pass

func get_cell(pos: Vector2i) -> GridCell:
	if in_bounds(pos):
		return cells[pos.x][pos.y]
	else:
		return null


func undo() -> void:
	if undo_stack.is_empty():
		return
	var last_move: Dictionary = undo_stack.pop_back()
	#print("\n new undo")
	#print("undo stack ", undo_stack)
	#print("undo target ",last_move["pos"], ", state ", last_move["current_state"], ", track ", last_move["current_track"])
	var cell: GridCell = get_cell(last_move["pos"])
	#print("during undo ",cell.grid_pos, ", state ",  cell.current_state, ", track ", cell.current_state)
	cell.current_state = last_move["current_state"]
	cell.current_track = last_move["current_track"]
	cell.refresh_visual()
	#print("after undo ",cell.grid_pos, ", state ",  cell.current_state, ", track ", cell.current_state)
	constraints_updated.emit(solution_checker.get_row_constraints(),solution_checker.get_col_constraints()) #TODO verify what this line does
	on_cell_changed(last_move["pos"])

func cell_is_track(pos: Vector2i) -> bool:
	if not in_bounds(pos):
		return false
	return cells[pos.x][pos.y].is_track

func in_bounds(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < current_level.columns and pos.y >= 0 and pos.y < current_level.rows
	
func get_cell_from_position(pos: Vector2):
	return get_cell((pos - global_position) / tile_size)
	
