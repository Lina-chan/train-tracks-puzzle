class_name PuzzleGrid
extends GridContainer

signal constraints_updated(row_colors: Array[Color], col_colors: Array[Color])
signal new_path_hint(hint:PathHint)
signal this_grid_solved()

@export var cell_scene		: PackedScene
@export var current_level	: PuzzleLevel
@export var color_selection : ColorSelection

const TrackType 			= TileTypes.TrackType
const PathHint 				= SolutionChecker.PathHint
const ConstraintColorName 	= ColorSelection.ConstraintColorName

var cells: Array[Array] = [] 
var undo_stack: Array[Dictionary] = [] 

var ncols: int = 0
var nrows: int = 0

func _ready() -> void:
	pass

func load_level(level: PuzzleLevel) -> void:
	#assert(level.validate(), "Invalid PuzzleLevel resource.")
	current_level = level
	ncols = current_level.columns
	nrows = current_level.rows
	undo_stack.clear()
	build_grid()

func reset_puzzle() -> void:
	undo_stack.clear()
	build_grid()
	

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

	var cells_to_load: Dictionary = {}
	
	for i in range(len(current_level.fixed_cells)):
		cells_to_load.get_or_add(current_level.fixed_cells[i].grid_pos, current_level.fixed_cells[i])
		
	for row in range(nrows):
		for col in range(ncols):
			var cell: GridCell = cell_scene.instantiate()
			cell.cell_toggled.connect(on_cell_toggled)
			cell.cell_changed.connect(on_cell_changed)
			var pos: Vector2i = Vector2i(col, row)
			var try_to_load: bool = cells_to_load.has(pos)
			if try_to_load:
				cell.setup(cells_to_load[pos])
			else:
				var new_data = CellData.new(true)
				cell.setup(new_data)
			cell.grid_pos = pos
			self.add_child(cell)
			cells[col][row] = cell
	
	update_constraints()

func on_cell_toggled(cell: GridCell) -> void:
	# Record this toggle for undo
	var last_move: Dictionary = { 
		"pos"  : cell.grid_pos,
		"current_tile_type" : cell.current_tile_type,
		"current_track_type" : cell.current_track_type
	}
	undo_stack.push_back(last_move)

func on_cell_changed(_pos) -> void:
	update_constraints()

func get_cell(pos: Vector2i) -> GridCell:
	if in_bounds(pos):
		return cells[pos.x][pos.y]
	else:
		return null

static func get_cell_from_array(pos: Vector2i, _cells:Array) -> GridCell:
	if in_array_bounds(pos, _cells):
		return _cells[pos.x][pos.y]
	else:
		return null

func undo() -> void:
	if undo_stack.is_empty():
		return
	var last_move: Dictionary = undo_stack.pop_back()
	#print("\n new undo")
	#print("undo stack ", undo_stack)
	#print("undo target ",last_move["pos"], ", type ", last_move["current_tile_type"], ", track ", last_move["current_track_type"])
	var cell: GridCell = get_cell(last_move["pos"])
	#print("during undo ",cell.grid_pos, ", type ",  cell.current_tile_type, ", track ", cell.current_tile_type)
	cell.current_tile_type = last_move["current_tile_type"]
	cell.current_track_type = last_move["current_track_type"]
	cell.refresh_visual()
	#print("after undo ",cell.grid_pos, ", type ",  cell.current_tile_type, ", track ", cell.current_tile_type)
	update_constraints() #TODO - verify what this line does
	on_cell_changed(last_move["pos"])

func cell_is_track(pos: Vector2i) -> bool:
	if not in_bounds(pos):
		return false
	return cells[pos.x][pos.y].is_track

func in_bounds(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < current_level.columns and pos.y >= 0 and pos.y < current_level.rows
	
static func in_array_bounds(pos: Vector2i, _cells :Array) -> bool:
	var _ncols = _cells.size()
	var _nrows = _cells[0].size()
	return pos.x >= 0 and pos.x < _ncols and pos.y >= 0 and pos.y < _nrows	
	
func get_cell_from_position(pos: Vector2) -> GridCell:
	return get_cell((pos - global_position) / get_tile_size())

func get_types_array() -> Array:
	var types : Array = []
	types.resize(ncols)
	for col in range(ncols):
		types[col] = []
		types[col].resize(nrows)
	for row in range(nrows):
		for col in range(ncols):
			var cell: GridCell = get_cell(Vector2i(col, row))
			types[col][row] = cell.current_tile_type
	return types
		
func update_constraints() -> void:
	var all_constraints : Array = SolutionChecker.get_all_constraints(nrows, ncols, current_level.col_clues, current_level.row_clues, get_types_array())
	var col_constr : Array = all_constraints[0]
	var row_constr : Array = all_constraints[1]
	var all_const_satisfied : bool = all_constraints[2]
	var col_colors : Array[Color] = color_selection.codes_to_colors(col_constr)
	var row_colors : Array[Color] = color_selection.codes_to_colors(row_constr)
	constraints_updated.emit(row_colors, col_colors)
	if all_const_satisfied:
		new_path_hint.emit(PathHint.SEARCH)
		var path_hint : PathHint = SolutionChecker.search_for_path(current_level.start, current_level.goal, cells, current_level.col_clues)
		new_path_hint.emit(path_hint)
		if SolutionChecker.path_exists(path_hint):
			for child in self.get_children():
				if child is GridCell:
					child.is_locked = 1
			this_grid_solved.emit()

func get_tile_size() -> float:
	var tile_size : float = size.x / columns
	return tile_size
