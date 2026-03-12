@tool
class_name PuzzleLevel2
extends Resource

const TrackState = States.TrackState

@export var columns: 	int = len(col_clues)
@export var rows: 		int = len(row_clues)

@export var col_clues: 	Array[int] = []
@export var row_clues: 	Array[int] = []

@export var point_a: 	int = randi_range(0, rows) #vertical position
@export var point_b: 	int = randi_range(0, columns) #horisontal position

@export var start: 	Vector2i = Vector2i(0, point_a) 
@export var goal: 	Vector2i = Vector2i(point_b, rows-1) 

@export var fixed_cells_length : int

#@export var fixed_cells_pos: 	Array[Vector2i] = []
#@export var fixed_tracks: 		Array[TrackState] = []

@export_tool_button("Generate fixed cells", "Callable") var function = generate_fixed_cells

@export var fixed_cells : Array[LevelDictionary]

func generate_fixed_cells():
	print("do shit!")
	for i in range(fixed_cells_length):
		fixed_cells.append(LevelDictionary.new())
