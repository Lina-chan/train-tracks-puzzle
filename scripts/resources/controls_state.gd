class_name ControlsState

extends Resource

enum MouseDragMode {FREE, LINE, BOX, MEASURE}

@export var current_mouse_drag_mode : MouseDragMode:
	get():
		return current_mouse_drag_mode
	set(value):
		if current_mouse_drag_mode != value:
			current_mouse_drag_mode = value
			emit_changed()
			
@export var current_track_type_selected_mode : int :
	get():
		return current_track_type_selected_mode
	set(value):
		if current_track_type_selected_mode != value:
			current_track_type_selected_mode = value
			emit_changed()
