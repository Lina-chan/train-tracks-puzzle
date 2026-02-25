## GridCell.gd
## Attach to a Control or Node2D that represents one cell in the grid.
## Handles toggling, locked (fixed) state, and hover visuals.
class_name GridCell
extends Node

# Emitted when the player toggles this cell.
signal cell_toggled(cell: GridCell, is_on: bool)

## Grid coordinate of this cell.
var grid_pos: Vector2i = Vector2i.ZERO

## When true the cell is a pre-placed track and cannot be changed.
@export var is_locked: bool = false

## Whether this cell currently has a track on it.
@export var is_track: bool = false

enum TileState {EMPTY, TRACK, INVALID}
@export var current_state = TileState.EMPTY

enum TrackState {LD, LU, MH, MV, RD, RU}
var TrackStateLocs = ["left_down","left_up","middle_h", "middle_v","right_down","right_up"]
@export var current_track = TrackState.LD

func _ready() -> void:
	pass


## Called by PuzzleGrid to set up this cell on load.
func setup(pos: Vector2i, locked: bool, track_on: bool) -> void:
	grid_pos  = pos
	is_locked = locked
	is_track  = track_on
	current_state = TileState.INVALID #TODO load state correctly
	current_track = TrackState.LD #TODO load track correctly
	_refresh_visual(1)

## Force-set the track state without emitting a signal (used by undo/reset).
func set_track_silent() -> void:
	_refresh_visual(1)

func _refresh_visual(silent_mode = 0) -> void:
	match current_state:
		TileState.EMPTY:
			$TileSprite.setTile("empty")
		TileState.INVALID:
			$TileSprite.setTile("invalid")
		TileState.TRACK:
			$TileSprite.setTile(TrackStateLocs[current_track])
	if silent_mode:
		return
	else:
		cell_toggled.emit(self, is_track)
		

func _toggle_track() -> void:
	if not is_locked:
		current_track = (current_track + 1) % TrackState.size()
		_refresh_visual()


func _toggle_cell_mode() -> void:
	if not is_locked:
		current_state = (current_state + 1) % TileState.size()
		_refresh_visual()
