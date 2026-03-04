extends Node

@onready var main_menu = $MainMenu
@onready var level_menu = $LevelMenu
@onready var gameplay = $Gameplay
@onready var win_screen = $WinScreen
@onready var level_space = $Gameplay/LevelSpace

func _ready() -> void:
	main_menu.show()
	gameplay.hide()
	level_menu.hide()

func _on_win() -> void:
	win_screen.show()

func _on_puzzle_solved() -> void:
	win_screen.show()


func _on_win_screen_restart() -> void:
	level_space._on_reset_pressed()


func _on_play() -> void:
	level_space.load_level("level_01")
	main_menu.hide()
	level_menu.hide()
	gameplay.show()


func _on_select_level() -> void:
	main_menu.hide()
	level_menu.show()


func _on_settings() -> void:
	main_menu.hide()
	level_menu.hide()


func _on_tutorial() -> void:
	main_menu.hide()
	level_menu.hide()


func _on_level_selected(level_name: Variant) -> void:
	level_space.load_level(level_name)
	main_menu.hide()
	level_menu.hide()
	gameplay.show()

func _on_back() -> void:
	main_menu.show()
	level_menu.hide()
	gameplay.hide()
