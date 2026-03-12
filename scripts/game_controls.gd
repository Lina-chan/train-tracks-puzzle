extends PanelContainer

signal undo_pressed()
signal reset_pressed()
signal not_empty_to_track_pressed()

@export var level_space: Control
@export var controls_state : ControlsState 
@export var mouse_drag_mode_bgr: ButtonGroup
@export var track_selected_bgr: ButtonGroup

const MouseDragMode = controls_state.MouseDragMode
const TrackType = TileTypes.TrackType

@export_subgroup("Buttons")
@export var measure_button		: Button 
@export var draw_line_button	: Button 
@export var draw_free_button	: Button 
@export var draw_box_button		: Button 
@export var empty_button		: Button 
@export var invalid_button		: Button 
@export var not_empty_button	: Button 
@export var middle_v_button		: Button 
@export var right_down_button	: Button 
@export var left_down_button	: Button 
@export var middle_h_button		: Button 
@export var right_up_button		: Button 
@export var left_up_button		: Button 


@onready var draw_mode_button_mapping :  Dictionary = {
	 MouseDragMode.MEASURE	: measure_button,
	 MouseDragMode.LINE		: draw_line_button,
	 MouseDragMode.FREE		: draw_free_button,
	 MouseDragMode.BOX		: draw_box_button,
}

@onready var track_selected_mode_mapping :  Dictionary = {
	TrackType.LEFT_DOWN			: left_down_button,
	TrackType.LEFT_UP			: left_up_button,
	TrackType.MIDDLE_HORIZONTAL	: middle_h_button,
	TrackType.MIDDLE_VERTICAL	: middle_v_button,
	TrackType.RIGHT_DOWN		: right_down_button,
	TrackType.RIGHT_UP			: right_up_button,
	-10 						: empty_button,
	-20							: invalid_button,
	-30							: not_empty_button,
}

func _ready() -> void:
	mouse_drag_mode_bgr.pressed.connect(_on_drag_mode_changed) 
	track_selected_bgr.pressed.connect(_on_track_selected_changed)
	for button in track_selected_bgr.get_buttons():
		button.toggled.connect(_on_track_button_toggled) #TODO - consoder rewriting this with a custom ButtonGroup class
	controls_state.changed.connect(_on_controls_state_changed)
	_on_controls_state_changed()

func load_new_state(state : ControlsState) -> void:
	controls_state.changed.disconnect(_on_controls_state_changed)
	controls_state = state 
	controls_state.changed.connect(_on_controls_state_changed)
	_on_controls_state_changed()

func _on_undo_pressed() -> void:
	undo_pressed.emit()

func _on_reset_pressed() -> void:
	reset_pressed.emit()

func _on_not_empty_to_track_pressed() -> void:
	not_empty_to_track_pressed.emit()

func _on_drag_mode_changed(button: BaseButton) -> void:
	controls_state.current_mouse_drag_mode = button.get_meta("MouseDragMode")
	
func _on_track_selected_changed(button: BaseButton) -> void:
	controls_state.current_track_type_selected_mode = button.get_meta("TrackType")
	
func _on_track_button_toggled(state : bool):
	if not state and track_selected_bgr.get_pressed_button() == null:
		controls_state.current_track_type_selected_mode = -1

func _on_controls_state_changed() -> void:
	draw_mode_button_mapping[controls_state.current_mouse_drag_mode].set_pressed(1)
	var current_track_type_selected_mode = controls_state.current_track_type_selected_mode
	if current_track_type_selected_mode != -1:
		track_selected_mode_mapping[current_track_type_selected_mode].set_pressed(1)
