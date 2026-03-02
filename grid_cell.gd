class_name GridCell
extends TextureButton

# Emitted when the player toggles this cell.
signal cell_toggled(cell: GridCell, is_on: bool)
signal cell_changed(pos: Vector2i)

## Grid coordinate of this cell.
var grid_pos: Vector2i = Vector2i.ZERO

@export var is_locked: bool = false
@export var is_track: int = 0

enum TileState {EMPTY, NOT_EMPTY, TRACK, INVALID}
@export var current_state = TileState.EMPTY

enum TrackState {LD, LU, MH, MV, RD, RU}
var TrackStateLocs = ["left_down","left_up","middle_h", "middle_v","right_up","right_down"]
@export var current_track = TrackState.LD

var image_dict =  {
	"left_down"		:	preload("res://assets/left_down.png"),
	"left_up"		:	preload("res://assets/left_up.png"),
	"middle_h"		:	preload("res://assets/middle_h.png"), 
	"middle_v"		:	preload("res://assets/middle_v.png"),
	"right_down"	:	preload("res://assets/right_down.png"),
	"right_up"		:	preload("res://assets/right_up.png"),
	"empty"			:	preload("res://assets/empty.png"),
	"not_empty"		:	preload("res://assets/not_empty.png"),
	"invalid"		:	preload("res://assets/invalid.png"),
}

# Tile type enum
enum TileType {
	EMPTY,
	MIDDLE_H,   	# ── left <-> right
	MIDDLE_V,     	# │  top  <-> bottom
	RIGHT_UP,     	# ╰  top  <-> right
	LEFT_UP,     	# ╯  top  <-> left
	RIGHT_DOWN,     # ╭  bottom <-> right
	LEFT_DOWN,     	# ╮  bottom <-> left
}

# Direction indices used throughout this system
enum Dir { UP = 0, RIGHT = 1, DOWN = 2, LEFT = 3 }

# Socket values: true = rail present on this side, false = no rail
# sockets[TileType][Dir] -> bool
const SOCKETS: Dictionary = {
	TileType.EMPTY:      	[false, false, false, false],
	TileType.MIDDLE_H: 		[false, true,  false, true ],
	TileType.MIDDLE_V:   	[true,  false, true,  false],
	TileType.RIGHT_UP:   	[true,  true,  false, false],
	TileType.LEFT_UP:   	[true,  false, false, true ],
	TileType.RIGHT_DOWN:   	[false, true,  true,  false],
	TileType.LEFT_DOWN:   	[false, false, true,  true ],
}

# Opposite direction lookup (used to find the socket that must match)
const OPPOSITE: Dictionary = {
	Dir.UP:    	Dir.DOWN,
	Dir.RIGHT:	Dir.LEFT,
	Dir.DOWN:	Dir.UP,
	Dir.LEFT:	Dir.RIGHT,
}

func _ready() -> void:
	pass
	#self.texture_normal  = image_dict["empty"]

## Called by PuzzleGrid to set up this cell on load.
func setup(pos: Vector2i, locked: bool, track : String = "LD") -> void:
	grid_pos  = pos
	is_locked = locked
	if is_locked:
		is_track  		= locked
		current_state 	= TileState.TRACK
		current_track 	= TrackState[track]
	else:
		current_state 	= TileState.EMPTY
		current_track 	= TrackState.LD
	refresh_visual()


func refresh_visual() -> void:
	match current_state:
		TileState.EMPTY:
			self.is_track = 0
			self.setTile("empty")
		TileState.NOT_EMPTY:
			self.is_track = 0
			self.setTile("not_empty")
		TileState.INVALID:
			self.is_track = -1
			self.setTile("invalid")
		TileState.TRACK:
			self.is_track = 1
			self.setTile(TrackStateLocs[current_track])
		
func _on_Button_gui_input(event):
	if event is InputEventMouseButton:
		if Input.is_action_pressed("left_click"):
			toggle_track()
		if Input.is_action_pressed("right_click"):
			toggle_cell_mode()

func toggle_track() -> void:
	if not is_locked:
		cell_toggled.emit(self)
		match current_state:
			TileState.EMPTY:
				current_state = TileState.NOT_EMPTY
			TileState.NOT_EMPTY:
				current_state = TileState.TRACK
			TileState.TRACK:
				@warning_ignore("int_as_enum_without_cast")
				current_track = (current_track + 1) % TrackState.size()
		refresh_visual()
		cell_changed.emit(self.grid_pos)

func toggle_cell_mode() -> void:
	if not is_locked:
		cell_toggled.emit(self)
		@warning_ignore("int_as_enum_without_cast")
		current_state = (current_state + 1) % TileState.size()
		refresh_visual()
		cell_changed.emit(self.grid_pos)

#Loads target tile when asked
func setTile(TileName):
	self.texture_normal = image_dict[TileName]
