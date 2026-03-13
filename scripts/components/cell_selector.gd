extends Control

@export var controls_state : ControlsState
@export var color_selection : ColorSelection
@export var puzzle_grid: PuzzleGrid

@export_category("Nodes")
@export var level_space: Container 
@export var title: Label 

var selecting : bool = false
var drag_start : Vector2
var select_box: Rect2
var MouseDragMode = ControlsState.MouseDragMode
var current_mouse_drag_mode = MouseDragMode.FREE
var current_track_type_selected_mode : int 
@onready var measure_mode_font = color_selection.measure_mode_font
@onready var measure_mode_font_size = color_selection.measure_mode_font_size

const TileType = TileTypes.TileType

func _ready():
	if get_parent() != null:
		controls_state = level_space.controls_state

func _on_grid_input(e: InputEvent) -> void:
	var event_position : Vector2 = get_viewport().get_mouse_position()
	if e is InputEventMouseButton and \
		e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				deselect_all()
				selecting = true
				drag_start = event_position
			if e.is_echo():
				selecting = false
				update_selected_cells()
				queue_redraw()
			if e.is_released():
				if drag_start.is_equal_approx(event_position):
					selecting = false
					puzzle_grid.get_cell_from_position(event_position).select()
					set_cells_state()
					puzzle_grid.get_cell_from_position(event_position).deselect()
				else:
					if current_mouse_drag_mode != MouseDragMode.MEASURE \
					and selecting:
						set_cells_state()
						deselect_all()
						selecting = false
						queue_redraw()
					selecting = false
				
	elif selecting and e is InputEventMouseMotion:
		resize_rect(event_position)
		update_selected_cells()
		queue_redraw()
	elif e is InputEventMouseButton and e.is_released() and \
		e.button_index == MOUSE_BUTTON_RIGHT:
			if selecting:
				selecting = false
				deselect_all()
				queue_redraw()
			else:
				puzzle_grid.get_cell_from_position(event_position).toggle_cell_mode()
		
func set_cells_state() -> void:
	var state_to_set : Variant
	var track_to_set : Variant
	var empty 		= TileType.EMPTY
	var invalid 	= TileType.INVALID
	var not_empty 	= TileType.NOT_EMPTY
	var track 		= TileType.TRACK
	if current_track_type_selected_mode < 0:
		match current_track_type_selected_mode:
			-10:
				state_to_set = empty
			-20:
				state_to_set = invalid
			-30:
				state_to_set = not_empty
		track_to_set = -1
	else:
		state_to_set = track
		track_to_set = current_track_type_selected_mode
	for cell in get_tree().get_nodes_in_group('selected_cells'):
		if cell.current_tile_type == invalid \
		and (state_to_set == track or state_to_set == not_empty): continue
		if current_track_type_selected_mode == -1:
			cell.toggle_track()
		else:
			cell.cell_toggled.emit(cell)
			cell.current_tile_type = state_to_set
			cell.current_track_type = track_to_set
			cell.refresh_visual()
			cell.cell_changed.emit(cell)

func _draw() -> void:
	if not selecting: return
	draw_rect(select_box, Color("00ffff00"))
	if current_mouse_drag_mode == MouseDragMode.MEASURE:
		var measured_length : int = get_tree().get_node_count_in_group('selected_cells')
		draw_string(
			measure_mode_font, drag_start, str(measured_length), 
			HORIZONTAL_ALIGNMENT_CENTER, -1, measure_mode_font_size)

func update_selected_cells():
	for cell in get_tree().\
	get_nodes_in_group('selectable_cell'):
		if cell.is_in_selection_box(select_box):
			cell.select()
		else:
			if current_mouse_drag_mode != MouseDragMode.FREE: 
				cell.deselect()

func toggle_cells(cells : Array[Node]):
	for cell in cells:
		cell.toggle_track()
		cell.deselect()

func deselect_all():
	for cell in get_tree().get_nodes_in_group('selected_cells'):
		cell.deselect()

func _on_controls_state_changed() -> void:
	current_mouse_drag_mode =  controls_state.current_mouse_drag_mode
	current_track_type_selected_mode = controls_state.current_track_type_selected_mode
	
func resize_rect(current_position: Vector2) -> void:
	var tile_size : float = puzzle_grid.get_tile_size()
	var x_min : int = min(drag_start.x, current_position.x)
	var y_min : int = min(drag_start.y, current_position.y)
	var width : int = max(drag_start.x, current_position.x) - x_min
	var height : int = max(drag_start.y, current_position.y) - y_min
	match current_mouse_drag_mode:
		MouseDragMode.BOX:
			select_box = Rect2(x_min, y_min, width, height)
		MouseDragMode.LINE,  MouseDragMode.MEASURE:
			if width > height:
				select_box = Rect2(x_min, y_min, width, tile_size)
			else:
				select_box = Rect2(x_min, y_min, tile_size, height)
		MouseDragMode.FREE:
			var half_tile_size : float = tile_size/2.0
			var quarter_tile_size : float = half_tile_size/2.0
			var x : float = current_position.x - quarter_tile_size
			var y : float = current_position.y - quarter_tile_size
			select_box = Rect2(x,y,half_tile_size,half_tile_size)

func load_state(state):
	controls_state = state
	controls_state.changed.connect(_on_controls_state_changed)
	_on_controls_state_changed()
