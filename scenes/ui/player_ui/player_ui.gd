class_name PlayerUI extends Control

# left to right, index 0 - 5
# hard coded for times sake
@export var ammo_sprites: Array[TextureRect]
@export var timer_label: RichTextLabel
@export var score_label: RichTextLabel

func show_ammo(curr_ammo: int):
	for sprite in ammo_sprites:
		sprite.hide()
	for i in range(curr_ammo):
		ammo_sprites[i].show()

func update_score(score: int):
	score_label.text = str(score)

func update_timer(time_sec: float):
	var minutes := int(time_sec) / 60
	var seconds := int(time_sec) % 60
	var milliseconds := int((time_sec - int(time_sec)) * 100)

	timer_label.text = "%d:%02d.%02d" % [
		minutes,
		seconds,
		milliseconds
	]
