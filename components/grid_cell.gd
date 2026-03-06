class_name GridCell
extends TextureButton

signal cell_toggled(cell: GridCell, is_on: bool)
signal cell_changed(pos: Vector2i)

@export var states_component: States
@export var color_selection : ColorSelection 

var grid_pos: Vector2i = Vector2i.ZERO

@export var is_locked: bool = false
@export var is_track: bool = false
@export var is_selected: bool = false

@export var current_state = states_component.TileState.EMPTY
@export var current_track = states_component.TrackState.LD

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
		current_state 	= states_component.TileState.TRACK
		@warning_ignore("int_as_enum_without_cast")
		current_track 	= track
		
	else:
		current_state 	= states_component.TileState.EMPTY
		current_track 	= states_component.TrackState.NA
	refresh_visual()


func refresh_visual() -> void:
	match current_state:
		states_component.TileState.EMPTY:
			is_track = 0
			current_track = states_component.TrackState.NA
			self.setTile("empty")
		states_component.TileState.NOT_EMPTY:
			is_track = 0
			current_track = states_component.TrackState.NA
			self.setTile("not_empty")
		states_component.TileState.INVALID:
			is_track = 0
			current_track = states_component.TrackState.NA
			self.setTile("invalid")
		states_component.TileState.TRACK:
			is_track = 1
			if current_track == states_component.TrackState.NA:
				current_track = states_component.TrackState.LD
			self.setTile(states_component.track_state_name(current_track))
	##for  debugging
	#var txt = states_component.tile_state_name(current_state) +"\n"+ states_component.track_state_name(current_track)
	#$Label.set_text(txt)
		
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
			states_component.TileState.EMPTY:
				current_state = states_component.TileState.NOT_EMPTY
			states_component.TileState.NOT_EMPTY:
				current_state = states_component.TileState.TRACK
			states_component.TileState.TRACK:
				@warning_ignore("int_as_enum_without_cast")
				current_track = (current_track + 1) % (states_component.TrackState.size()-1)
		refresh_visual()
		cell_changed.emit(self.grid_pos)

func toggle_cell_mode() -> void:
	if not is_locked:
		cell_toggled.emit(self)
		match current_state:
			states_component.TileState.EMPTY:
				current_state = states_component.TileState.INVALID
			states_component.TileState.NOT_EMPTY:
				current_state = states_component.TileState.INVALID
			states_component.TileState.TRACK:
				current_state = states_component.TileState.INVALID
			states_component.TileState.INVALID:
				current_state = states_component.TileState.EMPTY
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
	if is_locked: return
	if not is_selected: return
	is_selected = 0
	locked_cell_filter.hide()
	remove_from_group('selected_cells')
	
func is_in_selection_box(box:  Rect2):
	var p = global_position + size / 2
	return box.has_point(p)
	
	
