extends Node

func _ready() -> void:
	pass

func _on_win() -> void:
	$WinScreen.show()

func _on_puzzle_solved() -> void:
	$WinScreen.show()


func _on_win_screen_restart() -> void:
	$LevelSpace._on_reset_pressed()
