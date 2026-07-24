class_name DetectionComponent extends Area2D

@export var parent: HunterPlayer
@export var collisionShape: CollisionShape2D

@export var idle_radius: float = 0.0
@export var walk_radius: float = 50.0
@export var sprint_radius: float = 100.0
@export var shot_radius: float = 200.0
var current_radius := -1.0

func update_detection_area():

	var target_radius := idle_radius

	if parent.curr_action_state == parent.ACTION_STATE.SHOOT:
		target_radius = shot_radius
	else:
		match parent.curr_move_state:
			parent.MOVE_STATE.IDLE:
				target_radius = idle_radius
			parent.MOVE_STATE.WALKING:
				target_radius = walk_radius
			parent.MOVE_STATE.SPRINTING:
				target_radius = sprint_radius

	if current_radius == target_radius:
		return

	current_radius = target_radius
	collisionShape.shape.radius = current_radius
