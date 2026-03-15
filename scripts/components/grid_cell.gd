class_name GridCell
extends TextureButton

signal cell_toggled(cell: GridCell, is_on: bool)
signal cell_changed(pos: Vector2i)

@export var is_locked	: bool = false
@export var is_track	: bool = false
@export var is_selected	: bool = false
@export var current_tile_type  = TileType.EMPTY
@export var current_track_type = TrackType.NULL

@export_subgroup("Nodes")
@export var color_selection : ColorSelection
@export var label : Label 
@export var random_tiles_on : bool
@export var locked_cell_filter: ColorRect 


const TileType = TileTypes.TileType
const TrackType = TileTypes.TrackType

var grid_pos: Vector2i = Vector2i.ZERO
var rng = RandomNumberGenerator.new()

const image_dict :Dictionary = {
	"left_down"		          	:	preload("res://assets/tiles/left_down.png"),
	"left_up"		            :	preload("res://assets/tiles/left_up.png"),
	"middle_h"		          	:	preload("res://assets/tiles/middle_h.png"), 
	"middle_v"		          	:	preload("res://assets/tiles/middle_v.png"),
	"right_down"	          	:	preload("res://assets/tiles/right_down.png"),
	"right_up"		          	:	preload("res://assets/tiles/right_up.png"),
	"empty"			            :	preload("res://assets/tiles/empty.png"),
	"not_empty"		          	:	preload("res://assets/tiles/not_empty.png"),
	"invalid"		            :	preload("res://assets/tiles/invalid.png"),
	"grassland.invalid1"		:	preload("res://assets/tiles/grassland/invalid1.png"),
	"grassland.invalid2"		:	preload("res://assets/tiles/grassland/invalid2.png"),
	"grassland.invalid3"		:	preload("res://assets/tiles/grassland/invalid3.png"),
	"grassland.invalid4"		:	preload("res://assets/tiles/grassland/invalid4.png"),
	"grassland.invalid5"		:	preload("res://assets/tiles/grassland/invalid5.png"),
}

const random_tiles : Dictionary = {
	"grassland" = [
		"grassland.invalid1",
		"grassland.invalid2",
		"grassland.invalid3",
		"grassland.invalid4",
		"grassland.invalid5"
	]
}

func _ready() -> void:
	locked_cell_filter.set_color(color_selection.locked_grid_cell_color)
	if is_locked:
		locked_cell_filter.show()

func setup(new_data = CellData) -> void:
	load_new_data(new_data)

func load_new_data(cell_data = CellData) -> void:
	grid_pos = cell_data.grid_pos
	is_locked = cell_data.is_locked
	is_track = cell_data.is_track
	current_tile_type = cell_data.current_tile_type
	current_track_type = cell_data.current_track_type
	refresh_visual()

func refresh_visual() -> void:
	match current_tile_type:
		TileType.EMPTY:
			is_track = 0
			current_track_type = TrackType.NULL
			setTile("empty")
		TileType.NOT_EMPTY:
			is_track = 0
			current_track_type = TrackType.NULL
			setTile("not_empty")
		TileType.INVALID:
			is_track = 0
			current_track_type = TrackType.NULL
			if random_tiles_on:
				var subset : Array = get_random_tiles("grassland")
				var rand_int : int = rng.randi_range(0, subset.size()-1)
				setTile(subset[rand_int])
			else:
				setTile("invalid")
		TileType.TRACK:

			is_track = 1
			if current_track_type == TrackType.NULL:
				current_track_type = TrackType.LEFT_DOWN
			setTile(TileTypes.track_type_name(current_track_type))
	
		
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
		if current_track_type == TrackType.RIGHT_UP:
			current_tile_type = TileType.EMPTY
		else:
			match current_tile_type:
				TileType.EMPTY:
					current_tile_type = TileType.NOT_EMPTY
				TileType.NOT_EMPTY:
					current_tile_type = TileType.TRACK
				TileType.INVALID:
					current_tile_type = TileType.EMPTY
				TileType.TRACK:
					@warning_ignore("int_as_enum_without_cast")
					current_track_type = (current_track_type + 1) % (TrackType.size()-1)
		refresh_visual()
		cell_changed.emit(grid_pos)

func toggle_cell_mode() -> void:
	if not is_locked:
		cell_toggled.emit(self)
		match current_tile_type:
			TileType.EMPTY:
				current_tile_type = TileType.INVALID
			TileType.NOT_EMPTY:
				current_tile_type = TileType.EMPTY
			TileType.TRACK:
				current_tile_type = TileType.EMPTY
			TileType.INVALID:
				current_tile_type = TileType.EMPTY
		refresh_visual()
		cell_changed.emit(grid_pos)

func setTile(TileName):
	texture_normal = image_dict[TileName]
	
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
	var txt : String = str("MouseDragMode ", mouse_drag_mode, ",\nTrackState ",  track_selected_mode)
	label.set_text(txt)
	
func set_label_to_current_tile_type():
	var txt : String = str(
		"Tile Type ", TileTypes.tile_type_name(current_tile_type), 
		",\nTrack Type ", TileTypes.track_type_name(current_track_type)
		)
	label.set_text(txt)
	
func get_random_tiles(tileset_name : String) -> Array:
	return random_tiles[tileset_name]
