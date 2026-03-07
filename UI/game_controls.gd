extends PanelContainer

@export var controls_state : ControlsState
@export var states_component: States
@export var mouse_drag_mode_bgr: ButtonGroup
@export var track_selected_bgr: ButtonGroup

signal undo_pressed()
signal reset_pressed()
signal not_empty_to_track_pressed()

func _ready() -> void:
	mouse_drag_mode_bgr.pressed.connect(_on_drag_mode_changed) 
	track_selected_bgr.pressed.connect(_on_track_selected_changed)
	for button in track_selected_bgr.get_buttons():
		button.toggled.connect(_on_track_button_toggled)
		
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
