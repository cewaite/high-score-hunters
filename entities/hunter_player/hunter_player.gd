class_name HunterPlayer extends CharacterBody2D

@export_subgroup("Components")
@export var player_input: PlayerInputComponent
@export var move_comp: MovementComponent
@export var sprint_comp: SprintComponent
@export var gun_comp: GunComponent

@export var camera: PlayerCamera

func _process(delta: float) -> void:
	gun_comp.handle_aiming(get_global_mouse_position(), delta)
	camera.shift_camera_towards_mouse(get_global_mouse_position(), delta)
	
	if player_input.wants_shoot: # and can shoot
		gun_comp.shoot(get_global_mouse_position())

func _physics_process(delta: float) -> void:
	var input_vector = player_input.get_movement_input().normalized()
	if player_input.wants_sprint:
		sprint_comp.handle_sprint(input_vector, delta)
	else:
		move_comp.handle_move(input_vector, delta)
	move_and_slide()
