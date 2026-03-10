extends PanelContainer

signal undo_pressed()
signal reset_pressed()
signal not_empty_to_track_pressed()

@export var level_space: Control
@export var controls_state : ControlsState 
@export var states_component: States
@export var mouse_drag_mode_bgr: ButtonGroup
@export var track_selected_bgr: ButtonGroup

const MouseDragMode = controls_state.MouseDragMode
const TrackState = States.TrackState

@onready var draw_mode_button_mapping :  Dictionary = {
	 MouseDragMode.MEASURE : $"MarginContainer/HBoxContainer/Left Side/TopContainer/Margin/HBox/Measure",
	 MouseDragMode.LINE : $"MarginContainer/HBoxContainer/Left Side/MiddleContainer/Margin/HBox/DrawLine",
	 MouseDragMode.FREE : $"MarginContainer/HBoxContainer/Left Side/MiddleContainer/Margin/HBox/DrawFree",
	 MouseDragMode.BOX : $"MarginContainer/HBoxContainer/Left Side/MiddleContainer/Margin/HBox/DrawBox"
}

@onready var track_selected_mode_mapping :  Dictionary = {
	TrackState.LD	: $MarginContainer/HBoxContainer/RightSide/VBox/MiddleContainer/HBox/LeftDown,
	TrackState.LU	: $MarginContainer/HBoxContainer/RightSide/VBox/BottomContainer/HBox/LeftUp,
	TrackState.MH	: $MarginContainer/HBoxContainer/RightSide/VBox/BottomContainer/HBox/MiddleH,
	TrackState.MV	: $MarginContainer/HBoxContainer/RightSide/VBox/MiddleContainer/HBox/MiddleV,
	TrackState.RD	: $MarginContainer/HBoxContainer/RightSide/VBox/MiddleContainer/HBox/RightDown,
	TrackState.RU	: $MarginContainer/HBoxContainer/RightSide/VBox/BottomContainer/HBox/RightUp,
	-10 			: $MarginContainer/HBoxContainer/RightSide/VBox/TopContainer/HBox/Empty,
	-20				: $MarginContainer/HBoxContainer/RightSide/VBox/TopContainer/HBox/Invalid,
	-30				: $MarginContainer/HBoxContainer/RightSide/VBox/TopContainer/HBox/NotEmpty
}

func _ready() -> void:
	mouse_drag_mode_bgr.pressed.connect(_on_drag_mode_changed) 
	track_selected_bgr.pressed.connect(_on_track_selected_changed)
	for button in track_selected_bgr.get_buttons():
		button.toggled.connect(_on_track_button_toggled)
	controls_state.changed.connect(_on_controls_state_changed)
	_on_controls_state_changed()
	if get_parent() != null:
		controls_state= level_space.controls_state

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
	controls_state.current_track_selected_mode = button.get_meta("TrackState")
	
func _on_track_button_toggled(state : bool):
	if not state and track_selected_bgr.get_pressed_button() == null:
		controls_state.current_track_selected_mode = -1

func _on_controls_state_changed() -> void:
	draw_mode_button_mapping[controls_state.current_mouse_drag_mode].set_pressed(1)
	var current_track_selected_mode = controls_state.current_track_selected_mode
	if current_track_selected_mode != -1:
		track_selected_mode_mapping[current_track_selected_mode].set_pressed(1)
