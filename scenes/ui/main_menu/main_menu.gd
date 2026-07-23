class_name MainMenu extends Control

signal start_game

func _on_start_button_pressed() -> void:
	start_game.emit()


func _on_quit_button_pressed() -> void:
	pass # Replace with function body.
