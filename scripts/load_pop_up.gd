extends Control

@onready var save_indicator_button: TextureButton = %LoadIndicatorButton
@onready var timer: Timer = %Timer
@onready var label: Label = %Label
const NO_SAVE = preload("uid://bw5aorfky5d6w")
const CHECK_BLACK = preload("uid://ciiqsiqadgyg")

func _ready() -> void:
	self.hide()

func _on_load_game_started() -> void:
	save_indicator_button.disabled = true
	label.set_text("Save loading...")
	self.show()

func _on_load_game_completed() -> void:
	save_indicator_button.disabled = false
	save_indicator_button.texture_normal = CHECK_BLACK
	label.set_text("Save loaded!")
	timer.start()

func _on_timer_timeout() -> void:
	_close()

func _close():
	self.hide()

func _on_button_pressed() -> void:
	_close()


func _on_could_not_load_game() -> void:
	save_indicator_button.disabled = false
	save_indicator_button.texture_normal = NO_SAVE
	label.set_text("Save not found")
	timer.start()
