extends Control

signal play()
signal tutorial()
signal select_level()
signal settings()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.show()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_play_pressed() -> void:
	play.emit()


func _on_select_level_pressed() -> void:
	select_level.emit()


func _on_tutorial_pressed() -> void:
	tutorial.emit()


func _on_settings_pressed() -> void:
	settings.emit()


func _on_exit_pressed() -> void:
	get_tree().quit()
