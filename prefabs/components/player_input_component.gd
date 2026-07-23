class_name PlayerInputComponent extends InputComponent

var wants_sprint: bool = false
var wants_shoot: bool = false

func get_component_name() -> StringName: 
	return "PlayerInputComponent"

func _physics_process(delta: float) -> void:
	wants_sprint = Input.is_action_pressed("sprint")
	wants_shoot = Input.is_action_just_pressed("shoot")

func get_movement_input() -> Vector2:
	var move_vector = Vector2(
				Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"), 
				Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
			)
	move_vector = move_vector.normalized()
	return move_vector
