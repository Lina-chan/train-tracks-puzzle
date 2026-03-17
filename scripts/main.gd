extends Node

signal next_level_pressed()
signal level_progress_changed()

@export var color_selection : ColorSelection
 
@export_subgroup("Nodes")
@export var main_menu		: Control 
@export var level_menu		: Control 
@export var gameplay		: Control 
@export var win_screen		: Control 
@export var level_space		: Container 
@export var tutorial		: Control 
@export var settings		: Control 
@export var ui_background	: ColorRect 
@export var background		: ColorRect 
@export var game_title_bg	: ColorRect
@export var next_level		: Button 
@onready var save_game: SaveGame = %SaveGame

func _ready() -> void:
	_show_main_menu()
	ui_background.color = color_selection.gameplay_ui_background_color
	background.color = color_selection.gameplay_background_color
	game_title_bg.color = color_selection.game_title_bg_color
	level_space.level_progress_changed.connect(_on_level_progress_changed)
	save_game.load_game()
	level_menu.on_level_progress_changed()
	var str1 : String = "res://resources/levels/main/level_1.tres"
	var str2 : String = "res://resources/levels/main/level_1.tres.remap"
	print("\n\n"+str1)
	print(str1.remove_chars("res://resources/levels" + "/"))
	print(str1.get_basename())
	print("\n"+str2)
	print(str2.remove_chars("res://resources/levels" + "/"))
	print(str2.get_basename())
	
func _show_main_menu() -> void:
	main_menu.show()
	gameplay.hide()
	level_menu.hide()
	win_screen.hide()
	tutorial.hide()
	settings.hide()

func _on_win() -> void:
	next_level.show()
	win_screen.show()

func _on_puzzle_solved() -> void:
	next_level.show()
	win_screen.show()

func _on_win_screen_restart() -> void:
	level_space._on_reset_pressed()

func _on_play() -> void:
	level_space.play_button_pressed()
	gameplay.show()
	main_menu.hide()

func _on_select_level() -> void:
	level_menu.show()
	main_menu.hide()
	gameplay.hide()

func _on_settings() -> void:
	settings.show()

func _on_tutorial() -> void:
	tutorial.show()
	main_menu.hide()

func _on_level_selected(level_UID: String) -> void:
	level_space.load_level(level_UID)
	main_menu.hide()
	level_menu.hide()
	gameplay.show()

func _on_back() -> void:
	_show_main_menu()

func _on_next_level_pressed() -> void:
	next_level_pressed.emit()

func _on_level_started() -> void:
	next_level.hide()
	win_screen.hide()

func _on_level_progress_changed() -> void:
	level_progress_changed.emit()
	#save_game.save_game()


func _on_save_game() -> void:
	#save_game.save_game()
	pass


func _on_load_game() -> void:
	save_game.load_game()
	level_menu.on_level_progress_changed()
	
