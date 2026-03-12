class_name TileTypes

enum TileType {EMPTY, NOT_EMPTY, TRACK, INVALID}

enum TrackType {LEFT_DOWN, LEFT_UP, MIDDLE_HORIZONTAL, MIDDLE_VERTICAL, RIGHT_DOWN, RIGHT_UP, NULL = -1}

enum Dir { UP = 0, RIGHT = 1, DOWN = 2, LEFT = 3 }

const TileStateNames: Dictionary = {
	TileType.EMPTY		: "EMPTY",
	TileType.NOT_EMPTY	: "NOT_EMPTY",
	TileType.TRACK		: "TRACK",
	TileType.INVALID	: "INVALID",
}

const TrackStateNames: Dictionary = {
	TrackType.LEFT_DOWN				: "left_down",
	TrackType.LEFT_UP				: "left_up",
	TrackType.MIDDLE_HORIZONTAL		: "middle_h",
	TrackType.MIDDLE_VERTICAL		: "middle_v",
	TrackType.RIGHT_DOWN			: "right_down",
	TrackType.RIGHT_UP				: "right_up",
	TrackType.NULL					: "not_a_track",
}

const DIR_OFFSET := {
	Dir.UP		: Vector2i( 0, -1),
	Dir.RIGHT	: Vector2i( 1,  0),
	Dir.DOWN	: Vector2i( 0,  1),
	Dir.LEFT	: Vector2i(-1,  0),
	}

const SOCKETS: Dictionary = {
	TrackType.NULL					: [false, false, false, false],
	TrackType.MIDDLE_HORIZONTAL		: [false, true,  false, true ],
	TrackType.MIDDLE_VERTICAL		: [true,  false, true,  false],
	TrackType.RIGHT_UP				: [true,  true,  false, false],
	TrackType.LEFT_UP				: [true,  false, false, true ],
	TrackType.RIGHT_DOWN			: [false, true,  true,  false],
	TrackType.LEFT_DOWN				: [false, false, true,  true ],
}

const OPPOSITE: Dictionary = {
	Dir.UP		: Dir.DOWN,
	Dir.RIGHT	: Dir.LEFT,
	Dir.DOWN	: Dir.UP,
	Dir.LEFT	: Dir.RIGHT,
}

static func track_type_name(type : TrackType) -> String:
	return TrackStateNames[type]
	
static func tile_type_name(type : TileType) -> String:
	return TileStateNames[type]
