class_name PuzzleLevel
extends Resource

enum TrackState {LD, LU, MH, MV, RD, RU, NA = -1}

@export var row_clues: 	Array[int] = []
@export var col_clues: 	Array[int] = []

@export var columns: 	int = len(col_clues)
@export var rows: 		int = len(row_clues)

@export var point_a: 	int = randi_range(0, rows) #vertical position
@export var point_b: 	int = randi_range(0, columns) #horisontal position

@export var fixed_cells_pos: 	Array[Vector2i] = []
@export var fixed_tracks: 		Array[TrackState] = []

@export var start: 	Vector2i = Vector2i(0, point_a) 
@export var goal: 	Vector2i = Vector2i(point_b, columns-1) 
