class_name EndScreen extends Control

signal restart_game

@export var final_score_label: RichTextLabel



func _on_restart_button_pressed() -> void:
	restart_game.emit()


func _on_quit_button_pressed() -> void:
	get_tree().quit()
