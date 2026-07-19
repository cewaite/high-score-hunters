class_name MovementComponent extends Component

@export var parent: CharacterBody2D

@export var max_speed: float = 100
@export var acceleration: float = 1000
@export var friction: float = 3000

func get_component_name() -> StringName: 
	return "MovementComponent"

func handle_move(move_vector: Vector2, delta: float) -> void:
	if move_vector != Vector2.ZERO:
		# Smooth movement
		parent.velocity += move_vector * acceleration * delta
		parent.velocity = parent.velocity.limit_length(max_speed)
		
	else:
		# Slow down
		parent.velocity = parent.velocity.move_toward(Vector2.ZERO, friction * delta)
