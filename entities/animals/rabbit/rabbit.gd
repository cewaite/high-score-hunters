class_name Rabbit extends CharacterBody2D

enum ANIMAL_STATE {
	IDLE,
	WANDER,
	FLEE
}

const FULL_AI_DISTANCE := 800.0
const AI_UPDATE_INTERVAL := 0.25

var ai_timer := 0.0

@export var score: int = 50

@export var track_comp: TrackComponent
@export var animation_comp: AnimationComponent

@export var nav2d: NavigationAgent2D
@export var wander_area: Area2D
@export var hearing_area: Area2D

@export var wander_speed := 20.0
@export var run_speed := 200.0
@export var wander_radius := 100.0

@export var wander_timer_min := 3.0
@export var wander_timer_max := 5.0

@export var flee_timer_min := 2.0
@export var flee_timer_max := 4.0
@export var flee_segment_length := 100.0
@export var flee_total_distance := 400.0

var flee_time_remaining := 0.0

var curr_state: ANIMAL_STATE = ANIMAL_STATE.IDLE

var curr_speed := 0.0
var state_timer := 0.0

var flee_distance_remaining := 0.0
var flee_target: Node2D

var detected_player: Node2D = null

var game_manager: GameManager


func _ready():
	game_manager = get_tree().get_first_node_in_group("game_manager")
	enter_idle()



func _physics_process(delta):

	if curr_state != ANIMAL_STATE.FLEE and game_manager and game_manager.player:

		var dist_sq := global_position.distance_squared_to(
			game_manager.player.global_position
		)

		if dist_sq > FULL_AI_DISTANCE * FULL_AI_DISTANCE:

			ai_timer -= delta

			if ai_timer > 0:
				return

			ai_timer = AI_UPDATE_INTERVAL

	match curr_state:

		ANIMAL_STATE.IDLE:
			handle_idle(delta)

		ANIMAL_STATE.WANDER:
			handle_wander(delta)

		ANIMAL_STATE.FLEE:
			handle_flee(delta)


#-------------------------------------------------
# STATE FUNCTIONS
#-------------------------------------------------

func enter_idle():

	curr_state = ANIMAL_STATE.IDLE
	curr_speed = 0

	state_timer = randf_range(
		wander_timer_min,
		wander_timer_max
	)



func handle_idle(delta):

	state_timer -= delta

	# Check if player appears while idle
	var player = is_player_still_detected()

	if player:
		enter_flee(player)
	elif state_timer <= 0:
		enter_wander()


func enter_wander():

	curr_state = ANIMAL_STATE.WANDER
	curr_speed = wander_speed

	pick_new_destination()



func handle_wander(delta):

	var player = is_player_still_detected()

	if player:
		enter_flee(player)
		return


	navigate(delta)

	if nav2d.is_navigation_finished():
		enter_idle()


func enter_flee(player: Node2D):

	detected_player = player
	flee_target = player

	curr_state = ANIMAL_STATE.FLEE
	curr_speed = run_speed

	flee_distance_remaining = flee_total_distance

	flee_time_remaining = randf_range(
		flee_timer_min,
		flee_timer_max
	)

	pick_next_flee_destination()



func pick_next_flee_destination():

	# Final segment: attempt to hide in bush
	if flee_distance_remaining <= flee_segment_length:

		nav2d.target_position = get_random_bush_pos()
		return


	var flee_direction = (
		global_position - flee_target.global_position
	).normalized()


	# Rabbits flee unpredictably
	flee_direction = flee_direction.rotated(
		randf_range(-PI / 6.0, PI / 6.0)
	)


	nav2d.target_position = (
		global_position +
		flee_direction * flee_segment_length
	)



func handle_flee(delta):

	var player = is_player_still_detected()

	if player:
		detected_player = player
		flee_target = player

		# Stay frightened while the player is nearby.
		flee_time_remaining = randf_range(
			flee_timer_min,
			flee_timer_max
		)
	else:
		detected_player = null
		flee_time_remaining -= delta

	navigate(delta)

	if nav2d.is_navigation_finished():

		flee_distance_remaining -= flee_segment_length

		if flee_distance_remaining <= 0:

			if detected_player:
				flee_distance_remaining = flee_total_distance
				pick_next_flee_destination()
			elif flee_time_remaining <= 0:
				enter_idle()
			else:
				flee_distance_remaining = flee_total_distance
				pick_next_flee_destination()

		else:
			pick_next_flee_destination()


#-------------------------------------------------
# MOVEMENT
#-------------------------------------------------

func navigate(delta):
	if nav2d.is_navigation_finished():
		return
	var next := nav2d.get_next_path_position()
	var direction := global_position.direction_to(next)
	position += direction * curr_speed * delta
	if animation_comp:
		animation_comp.update_direction(direction)
	if curr_speed > 0 and track_comp:
		track_comp.place_track(direction)



#-------------------------------------------------
# DESTINATION SELECTION
#-------------------------------------------------

func is_player_still_detected() -> Node2D:
	for area in hearing_area.get_overlapping_areas():
		if area is DetectionComponent:
			return area.parent
	return null


func pick_new_destination():

	var random_point = get_random_point_in_circle(
		wander_radius,
		global_position
	)

	var random_bush = get_random_bush_pos()


	nav2d.target_position = [
		random_point,
		random_bush
	].pick_random()



func get_random_point_in_circle(
	radius: float,
	center := Vector2.ZERO
) -> Vector2:

	var angle = randf() * TAU
	var r = radius * sqrt(randf())

	return center + Vector2(cos(angle), sin(angle)) * r



func get_random_bush_pos() -> Vector2:

	var bushes: Array[Area2D] = []


	for area in wander_area.get_overlapping_areas():

		if area.is_in_group("bush"):
			bushes.append(area)


	if bushes.is_empty():

		return get_random_point_in_circle(
			wander_radius,
			global_position
		)


	return bushes.pick_random().global_position



#-------------------------------------------------
# DETECTION
#-------------------------------------------------

func _on_hearing_area_2d_area_entered(area: Area2D) -> void:

	if area is DetectionComponent:

		detected_player = area.parent
		enter_flee(detected_player)



func _on_hearing_area_2d_area_exited(area: Area2D) -> void:

	if area is DetectionComponent:

		if area.parent == detected_player:
			detected_player = null



#-------------------------------------------------
# DEATH
#-------------------------------------------------

func die():

	SignalController.animal_death.emit(score)

	queue_free()
