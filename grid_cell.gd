class_name GridCell
extends TextureButton

# Emitted when the player toggles this cell.
signal cell_toggled(cell: GridCell, is_on: bool)

## Grid coordinate of this cell.
var grid_pos: Vector2i = Vector2i.ZERO

@export var spriteFoldersLocation:= 'res://assets'

@export var is_locked: bool = false
@export var is_track: bool = false

enum TileState {EMPTY, TRACK, INVALID}
@export var current_state = TileState.EMPTY

enum TrackState {LD, LU, MH, MV, RD, RU}
var TrackStateLocs = ["left_down","left_up","middle_h", "middle_v","right_down","right_up"]
@export var current_track = TrackState.LD

func _ready() -> void:
	var path = ''.join([spriteFoldersLocation,'/','empty','.png'])
	self.texture_normal  = load(path)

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
			self.setTile("empty")
		TileState.INVALID:
			self.setTile("invalid")
		TileState.TRACK:
			self.setTile(TrackStateLocs[current_track])
	if silent_mode:
		return
	else:
		cell_toggled.emit(self, is_track)
		
func _on_Button_gui_input(event):
	if event is InputEventMouseButton:
		if Input.is_action_pressed("left_click"):
			toggle_track()
		if Input.is_action_pressed("right_click"):
			toggle_cell_mode()

func toggle_track() -> void:
	if not is_locked:
		if current_state  ==  TileState.EMPTY:
			current_state = TileState.TRACK
		@warning_ignore("int_as_enum_without_cast")
		current_track = (current_track + 1) % TrackState.size()
		_refresh_visual()

func toggle_cell_mode() -> void:
	if not is_locked:
		@warning_ignore("int_as_enum_without_cast")
		current_state = (current_state + 1) % TileState.size()
		_refresh_visual()

#Loads target tile when asked
func setTile(TileName):
	var path = ''.join([spriteFoldersLocation,'/',TileName,'.png'])
	self.texture_normal  = load(path)
