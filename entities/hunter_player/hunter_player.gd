class_name HunterPlayer extends CharacterBody2D

enum MOVE_STATE { 
	IDLE,
	WALKING,
	SPRINTING,
	RELOADING
}

enum ACTION_STATE { 
	NONE,
	SHOOT,
	RELOAD
}

@export_subgroup("Components")
@export var player_input: PlayerInputComponent
@export var move_comp: MovementComponent
@export var sprint_comp: SprintComponent
@export var gun_comp: GunComponent
@export var detection_comp: DetectionComponent

@export var camera: PlayerCamera

var curr_move_state: MOVE_STATE = MOVE_STATE.WALKING
var curr_action_state: ACTION_STATE = ACTION_STATE.SHOOT

func _physics_process(delta):
	update_movement_state()
	update_action_state()
	detection_comp.update_detection_area()
	handle_movement(delta)
	handle_actions(delta)
	move_and_slide()

func update_movement_state():
	if player_input.wants_sprint: # and can sprint
		curr_move_state = MOVE_STATE.SPRINTING
	
	elif player_input.get_movement_input() != Vector2.ZERO:
		curr_move_state = MOVE_STATE.WALKING
	
	else:
		curr_move_state = MOVE_STATE.IDLE

func update_action_state():
	# elif player_input.wants_relaod
	
	if player_input.wants_shoot and gun_comp.can_shoot():
		curr_action_state = ACTION_STATE.SHOOT
	
	else:
		curr_action_state = ACTION_STATE.NONE

func handle_movement(delta: float) -> void:
	var input_vector = player_input.get_movement_input().normalized()
	if player_input.wants_sprint: # and can sprint
		sprint_comp.handle_sprint(input_vector, delta)
	else:
		move_comp.handle_move(input_vector, delta)
	move_and_slide()

func handle_actions(delta: float) -> void:
	gun_comp.handle_aiming(get_global_mouse_position(), delta)
	camera.shift_camera_towards_mouse(get_global_mouse_position(), delta)
	
	if player_input.wants_shoot and gun_comp.can_shoot():
		gun_comp.shoot(get_global_mouse_position())
