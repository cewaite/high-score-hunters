class_name TreeObject extends StaticBody2D

@export var sprite: Sprite2D
@export var decreased_opacity: float = 0.3 # Value Sprite opacity is decreased to 0 - 1
@export var opacity_speed: float = 0.5 # how quick opacity is decreased secs

var player_under_tree: bool = false
var mouse_on_tree: bool = false

func reset_opacity():
	sprite.self_modulate.a = lerp(self_modulate.a, 1.0, opacity_speed)

func decrease_opacity():
	sprite.self_modulate.a = lerp(self_modulate.a, decreased_opacity, opacity_speed)

# Area should only be on player level but check to make sure
func _on_transparency_detector_body_entered(body: Node2D) -> void:
	player_under_tree = true
	if body is HunterPlayer:
		decrease_opacity()

func _on_transparency_detector_body_exited(body: Node2D) -> void:
	player_under_tree = false
	if body is HunterPlayer and not mouse_on_tree:
		reset_opacity()

func _on_transparency_detector_mouse_entered() -> void:
	mouse_on_tree = true
	decrease_opacity()

func _on_transparency_detector_mouse_exited() -> void:
	mouse_on_tree = false
	if not player_under_tree:
		reset_opacity()
