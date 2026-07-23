class_name DetectionComponent extends Area2D

@export var parent: HunterPlayer
@export var collisionShape: CollisionShape2D

@export var idle_radius: float = 0.0
@export var walk_radius: float = 50.0
@export var sprint_radius: float = 100.0
@export var shot_radius: float = 200.0

func update_detection_area():
	if parent.curr_action_state == parent.ACTION_STATE.SHOOT:
		collisionShape.shape.radius = shot_radius
	else:
		match parent.curr_move_state:
			parent.MOVE_STATE.IDLE:
				collisionShape.shape.radius = idle_radius
			parent.MOVE_STATE.WALKING:
				collisionShape.shape.radius = walk_radius
			parent.MOVE_STATE.SPRINTING:
				collisionShape.shape.radius = sprint_radius
			_:
				collisionShape.shape.radius = idle_radius
				print_debug("Unknown Status being passed")
