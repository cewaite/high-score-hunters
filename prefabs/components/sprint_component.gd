class_name SprintComponent extends Component

@export var parent: CharacterBody2D

@export var max_speed: float = 200
@export var acceleration: float = 2000
@export var friction: float = 3000


func get_component_name() -> StringName: 
	return "SprintComponent"

func handle_sprint(move_vector: Vector2, delta: float):
	if move_vector != Vector2.ZERO:
		# Smooth movement
		parent.velocity += move_vector * acceleration * delta
		parent.velocity = parent.velocity.limit_length(max_speed)
	else:
		# Slow down
		parent.velocity = parent.velocity.move_toward(Vector2.ZERO, friction * delta)
