class_name States
extends Node

enum TileState {EMPTY, NOT_EMPTY, TRACK, INVALID}

enum TrackState {LD, LU, MH, MV, RD, RU, NA = -1} #Also created in 

@export var TileStateNames: Dictionary = {
	TileState.EMPTY: "EMPTY",
	TileState.NOT_EMPTY: "NOT_EMPTY",
	TileState.TRACK: "TRACK",
	TileState.INVALID: "INVALID",
}

@export var TrackStateLocs: Dictionary = {
	TrackState.LD: "left_down",
	TrackState.LU: "left_up",
	TrackState.MH: "middle_h",
	TrackState.MV: "middle_v",
	TrackState.RD: "right_down",
	TrackState.RU: "right_up",
	TrackState.NA: "NA",
}

func _ready() -> void:
	pass 

func track_state_name(state : TrackState) -> String:
	return TrackStateLocs[state]
	
func tile_state_name(state : TileState) -> String:
	return TileStateNames[state]
