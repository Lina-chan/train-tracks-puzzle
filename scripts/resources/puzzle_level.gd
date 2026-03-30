class_name PuzzleLevel
extends Resource

const TrackType = TileTypes.TrackType
const levels_folder : String = LevelList.levels_folder

@export var name		: 	String = "level 01"
@export var columns		: 	int = 4
@export var rows		: 	int = 4
@export var point_a		: 	int = 1 #vertical position
@export var point_b		: 	int = 3 #horisontal position

@export var col_clues: Array[int] = []
@export var row_clues: Array[int] = []
@export var start: Vector2i
@export var goal:  Vector2i
@export var fixed_cells: Array[CellData]

#static func path_to_level_id(path: String) -> String:
	#path.remove_chars(levels_folder + "/")
	#path.get_basename()
	#return 
