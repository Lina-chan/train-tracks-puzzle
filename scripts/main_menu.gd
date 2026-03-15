extends Control

signal play()
signal tutorial()
signal select_level()
signal settings()
signal save_game()
signal load_game()

@export var color_selection : ColorSelection 
@export var background: ColorRect

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	background.color = color_selection.main_menu_color
	self.show()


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


func _on_save_game_pressed() -> void:
	save_game.emit()


func _on_load_game_pressed() -> void:
	load_game.emit()
