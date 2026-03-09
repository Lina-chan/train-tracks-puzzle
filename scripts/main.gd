extends Node

@onready var main_menu: Control = $MainMenu
@onready var level_menu: Control = $LevelMenu
@onready var gameplay: Control = $Gameplay
@onready var win_screen: Control = $WinScreen
@onready var level_space: VBoxContainer = $Gameplay/VBoxContainer/HBoxContainer/LevelSpace
@onready var tutorial: Control = $Tutorial
@onready var settings: Control = $Settings
@onready var ui_background: ColorRect = $Gameplay/VBoxContainer/UIBackground
@onready var background: ColorRect = $Gameplay/Background
@onready var game_title_bg: ColorRect = $Gameplay/VBoxContainer/GameTitleBG

@export var color_selection : ColorSelection 

func _ready() -> void:
	main_menu.show()
	gameplay.hide()
	level_menu.hide()
	win_screen.hide()
	tutorial.hide()
	settings.hide()
	ui_background.color = color_selection.gameplay_ui_background_color
	background.color = color_selection.gameplay_background_color
	game_title_bg.color = color_selection.game_title_bg_color

func _on_win() -> void:
	win_screen.show()

func _on_puzzle_solved() -> void:
	win_screen.show()

func _on_win_screen_restart() -> void:
	level_space._on_reset_pressed()

func _on_play() -> void:
	level_space.load_level("level_01")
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

func _on_level_selected(level_name: Variant) -> void:
	level_space.load_level(level_name)
	main_menu.hide()
	level_menu.hide()
	gameplay.show()

func _on_back() -> void:
	_ready()
