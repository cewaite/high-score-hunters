class_name Track extends Node2D

@export var sprite: Sprite2D
@export var fade_time: float = 5.0



func _ready()-> void:
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(sprite, "modulate:a", 0.0, fade_time)

	await tween.finished

	call_deferred("queue_free")
