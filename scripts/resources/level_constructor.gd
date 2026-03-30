@tool
class_name LevelConstructor
extends Resource

const TileType = TileTypes.TileType

@export_subgroup("Level Constructor")
@export var _folder_to				:	String = "res://resources/levels/"
@export var _level_name				: 	String = "level 01"
@export var _level_id				:	int = 0
@export var _columns				: 	int = 4
@export var _rows					: 	int = 4
@export var _point_a				: 	int = 1 #vertical position
@export var _point_b				: 	int = 3 #horisontal position
@export var _fixed_cells_length 	: 	int = 2

@export_tool_button("Create Level", "Callable") var function = create_level

@export_subgroup("Level Converter")
@export var name_from 	: String = "level_01"
@export var folder_from : String = "resources/levels/" #Without res"// !!!
@export var name_to 	: String = "level_01"
@export var filename_to : String = "level_01"
@export var folder_to 	: String = "res://resources/levelsV2/"
@export_tool_button("Convert Level", "Callable") var function2 = convert_level

func create_level():
	print("Started creating level")
	var _new_level : PuzzleLevel = PuzzleLevel.new()
	_new_level.name = _level_name
	_new_level.columns = _columns
	_new_level.rows = _rows
	_new_level.col_clues.resize(_columns)
	_new_level.row_clues.resize(_rows)
	_new_level.point_a = _point_a
	_new_level.point_b = _point_b
	_new_level.start = Vector2i(0, _point_a)
	_new_level.goal  = Vector2i(_point_b, _rows-1) 
	for i in range(_fixed_cells_length):
		_new_level.fixed_cells.append(CellData.new())
	save_level(_new_level, _folder_to + "level_%s.tres" % str(_level_id))

func convert_level(): #V1 to V2
	print("Started converting level")
	var source_path : String = folder_from + name_from + ".tres"
	print(source_path)
	var source_level : PuzzleLevel = ResourceLoader.load(source_path, "Resource", ResourceLoader.CACHE_MODE_IGNORE)
	print("Loaded")
	var new_level : PuzzleLevel = PuzzleLevel.new()
	new_level.name 		= filename_to
	new_level.columns 	= source_level.columns
	new_level.rows 		= source_level.rows
	new_level.col_clues = source_level.col_clues
	new_level.row_clues = source_level.row_clues
	new_level.point_a 	= replace_null_int(source_level.point_a)
	new_level.point_b 	= replace_null_int(source_level.point_b)
	new_level.start 	= replace_null_Vector2i(source_level.start)
	new_level.goal  	= replace_null_Vector2i(source_level.goal)
	print("New value assigned")
	for i in range(source_level.fixed_cells_pos.size()):
		var fixed_cell : CellData = CellData.new()
		fixed_cell.grid_pos = source_level.fixed_cells_pos[i]
		fixed_cell.current_track_type = source_level.fixed_tracks[i]
		fixed_cell.current_tile_type  = TileType.TRACK
		fixed_cell.is_locked	= true
		fixed_cell.is_track		= true
		fixed_cell.is_selected	= false
		new_level.fixed_cells.append(fixed_cell)
	print("CellData created")
	var target_path : String = folder_to + filename_to + ".tres"
	print(target_path)
	save_level(new_level,target_path)
	
static func replace_null_int(int_to_replace) -> int:
	if int_to_replace == null:
		return 0 
	else: 
		return int_to_replace

static func replace_null_Vector2i(vec_to_replace) -> Vector2i:
	if vec_to_replace == null:
		return Vector2i.ZERO
	else: 
		return vec_to_replace
		
static func save_level(res : Resource, path : String) -> void:
	print ("Saving "+ path)
	var saving = ResourceSaver.save(res, path)
	if saving != OK:
		print('Error')
		print(saving)
	else:
		print("Saved %s" % path)
