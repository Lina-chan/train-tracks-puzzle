extends Node

signal next_level_pressed()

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
	#save_game.load_game()
	SignalBus.level_selected.connect(_on_level_selected)
	SignalBus.back_to_menu.connect(_on_back)
	SignalBus.puzzle_solved.connect(_on_puzzle_solved)
	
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

func _on_puzzle_solved(_level_name) -> void:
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

func _on_level_selected(level_name: String) -> void:
	level_space.load_level(level_name)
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


func _on_save_game() -> void:
	#save_game.save_game()
	pass


func _on_load_game() -> void:
	pass
	#save_game.load_game()
	#level_menu.on_level_progress_changed()
	
