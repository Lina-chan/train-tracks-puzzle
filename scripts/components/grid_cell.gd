class_name GridCell
extends TextureButton

signal cell_toggled(cell: GridCell, is_on: bool)
signal cell_changed(pos: Vector2i)

@export var states_component: States
@export var color_selection : ColorSelection
@export var label : Label 

const TileState = states_component.TileState
const TrackState = states_component.TrackState

var grid_pos: Vector2i = Vector2i.ZERO

@export var is_locked: bool = false
@export var is_track: bool = false
@export var is_selected: bool = false

@export var current_state = TileState.EMPTY
@export var current_track = TrackState.LD

@onready var locked_cell_filter: ColorRect = $LockedCellFilter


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

func _ready() -> void:
	locked_cell_filter.set_color(color_selection.locked_grid_cell_color)
	if is_locked:
		locked_cell_filter.show()

func setup(pos: Vector2i, locked: bool, track: int) -> void:
	grid_pos  = pos
	is_locked = locked
	if is_locked:
		is_track  		= locked
		current_state 	= TileState.TRACK
		@warning_ignore("int_as_enum_without_cast")
		current_track 	= track
		
	else:
		current_state 	= TileState.EMPTY
		current_track 	= TrackState.NA
	refresh_visual()


func refresh_visual() -> void:
	match current_state:
		TileState.EMPTY:
			is_track = 0
			current_track = TrackState.NA
			self.setTile("empty")
		TileState.NOT_EMPTY:
			is_track = 0
			current_track = TrackState.NA
			self.setTile("not_empty")
		TileState.INVALID:
			is_track = 0
			current_track = TrackState.NA
			self.setTile("invalid")
		TileState.TRACK:
			is_track = 1
			if current_track == TrackState.NA:
				current_track = TrackState.LD
			self.setTile(states_component.track_state_name(current_track))
	
		
func _on_Button_gui_input(_event):
	pass
	#if event is InputEventMouseButton:
		#if Input.is_action_pressed("left_click"):
			#toggle_track()
		#if Input.is_action_pressed("right_click"):
			#toggle_cell_mode()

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
				current_track = (current_track + 1) % (TrackState.size()-1)
		refresh_visual()
		cell_changed.emit(self.grid_pos)

func toggle_cell_mode() -> void:
	if not is_locked:
		cell_toggled.emit(self)
		match current_state:
			TileState.EMPTY:
				current_state = TileState.INVALID
			TileState.NOT_EMPTY:
				current_state = TileState.EMPTY
			TileState.TRACK:
				current_state = TileState.EMPTY
			TileState.INVALID:
				current_state = TileState.EMPTY
		refresh_visual()
		cell_changed.emit(self.grid_pos)

func setTile(TileName):
	self.texture_normal = image_dict[TileName]
	
func select():
	if is_locked: return
	if is_selected: return
	is_selected = 1
	locked_cell_filter.set_color(color_selection.selected_cell_color)
	locked_cell_filter.show()
	add_to_group('selected_cells')

func deselect():
	if not is_selected: return
	is_selected = 0
	locked_cell_filter.hide()
	remove_from_group('selected_cells')
	
func is_in_selection_box(box:  Rect2):
	var p = global_position + size / 2
	return box.has_point(p)
	
func set_label(mouse_drag_mode, track_selected_mode):
	var txt : String = str("MouseDragMode " , mouse_drag_mode , ",\nTrackState " ,  track_selected_mode)
	$Label.set_text(txt)
	
func set_label_to_current_state():
	var txt : String = str("State " , states_component.tile_state_name( current_state), ",\nTrack " ,  states_component.track_state_name(current_track))
	$Label.set_text(txt)
	
