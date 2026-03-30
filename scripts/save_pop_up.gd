extends Control

@onready var save_indicator_button: TextureButton = %SaveIndicatorButton
@onready var timer: Timer = %Timer
@onready var label: Label = %Label

func _ready() -> void:
	self.hide()

func _on_save_game_started() -> void:
	save_indicator_button.disabled = true
	label.set_text("Saving...")
	self.show()

func _on_save_game_completed() -> void:
	save_indicator_button.disabled = false
	label.set_text("Saved!")
	timer.start()

func _on_timer_timeout() -> void:
	_close()

func _close():
	self.hide()

func _on_button_pressed() -> void:
	_close()
