extends Button

signal toggle_cell_mode
signal toggle_track

func _on_Button_gui_input(event):
	if event is InputEventMouseButton:
		if Input.is_action_pressed("left_click"):
			toggle_track.emit()
		if Input.is_action_pressed("right_click"):
			toggle_cell_mode.emit()
