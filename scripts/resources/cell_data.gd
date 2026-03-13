class_name CellData
extends Resource
const TrackType =  TileTypes.TrackType
const TileType =  TileTypes.TileType

@export var grid_pos			: Vector2i = Vector2i.ZERO
@export var current_tile_type  	: TileType = TileType.TRACK
@export var current_track_type 	: TrackType
@export var is_locked			: bool = true
@export var is_track			: bool = true
@export var is_selected			: bool = false

func _init(blank_cell :bool = false):
	if blank_cell:
		current_tile_type = TileType.EMPTY
		current_track_type = TrackType.NULL
		is_locked = false
		is_track =  false
		is_selected = false
