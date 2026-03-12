class_name States

enum TileState {EMPTY, NOT_EMPTY, TRACK, INVALID}

enum TrackState {LD, LU, MH, MV, RD, RU, NA = -1} #Also created in resource

const TileStateNames: Dictionary = {
	TileState.EMPTY: 		"EMPTY",
	TileState.NOT_EMPTY: 	"NOT_EMPTY",
	TileState.TRACK: 		"TRACK",
	TileState.INVALID: 		"INVALID",
}

const TrackStateLocs: Dictionary = {
	TrackState.LD: "left_down",
	TrackState.LU: "left_up",
	TrackState.MH: "middle_h",
	TrackState.MV: "middle_v",
	TrackState.RD: "right_down",
	TrackState.RU: "right_up",
	TrackState.NA: "NA",
}

# Direction indices used throughout this system
enum Dir { UP = 0, RIGHT = 1, DOWN = 2, LEFT = 3 }

const DIR_OFFSET := {
	Dir.UP		:	Vector2i( 0, -1),
	Dir.RIGHT	:	Vector2i( 1,  0),
	Dir.DOWN	:	Vector2i( 0,  1),
	Dir.LEFT	:	Vector2i(-1,  0),
	}

const SOCKETS: Dictionary = {
	TrackState.NA:	[false, false, false, false],
	TrackState.MH:	[false, true,  false, true ],
	TrackState.MV:	[true,  false, true,  false],
	TrackState.RU:	[true,  true,  false, false],
	TrackState.LU:	[true,  false, false, true ],
	TrackState.RD:	[false, true,  true,  false],
	TrackState.LD:	[false, false, true,  true ],
}

const OPPOSITE: Dictionary = {
	Dir.UP:		Dir.DOWN,
	Dir.RIGHT:	Dir.LEFT,
	Dir.DOWN:	Dir.UP,
	Dir.LEFT:	Dir.RIGHT,
}

static func track_state_name(state : TrackState) -> String:
	return TrackStateLocs[state]
	
static func tile_state_name(state : TileState) -> String:
	return TileStateNames[state]
