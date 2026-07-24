class_name PauseMenu extends Control

signal resume_game

func _on_resume_button_pressed() -> void:
	resume_game.emit()


func _on_quit_button_pressed() -> void:
	get_tree().quit()
