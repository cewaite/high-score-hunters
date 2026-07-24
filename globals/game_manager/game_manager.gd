class_name GameManager extends Node

const HUNTER_PLAYER = preload("uid://dldsbw87ydarb")
const FOREST_LEVEL_1_UNPACKED = preload("uid://bfk8n61exw5s")

@export var ui: UIManager
@export var main_menu_camera: Camera2D

@export var curr_level: ForestLevel

@export var daylight_timer: Timer
@export var daylight_fade_time: float = 10.0

var player: HunterPlayer

var day_fading := false
var total_score := 0


func _ready() -> void:
	SignalController.animal_death.connect(_update_score)
	create_level() #Playerless menu level
	ui.fade_in()



func _physics_process(delta: float) -> void:

	if not daylight_timer.is_stopped():

		ui.player_ui.update_timer(daylight_timer.time_left)

		if daylight_timer.time_left < daylight_fade_time and not day_fading:
			day_fading = true
			ui.fade_out_dayend(daylight_fade_time)



#-------------------------------------------------
# GAME FLOW
#-------------------------------------------------

func _on_ui_manager_start() -> void:

	await ui.fade_out()

	start_game()

	await ui.fade_in()



func start_game():

	reset_game_state()

	await remove_level()

	create_level()

	create_player()

	setup_game_ui()

	daylight_timer.start()



func return_to_menu():

	await remove_player()

	await remove_level()

	create_level() # Playerless Menu Level

	main_menu_camera.enabled = true

	ui.reset_screens()

#-------------------------------------------------
# LEVEL MANAGEMENT
#-------------------------------------------------

func create_level():

	curr_level = FOREST_LEVEL_1_UNPACKED.instantiate() as ForestLevel
	add_child(curr_level)



func remove_level():

	if curr_level:

		print("Deleting level: ", curr_level.name)

		var old_level = curr_level
		old_level.queue_free()

		await old_level.tree_exited

		print("Level deleted")

		curr_level = null



#-------------------------------------------------
# PLAYER MANAGEMENT
#-------------------------------------------------

func create_player():

	player = HUNTER_PLAYER.instantiate() as HunterPlayer

	player.global_position = curr_level.player_spawn.global_position

	player.gun_comp.gun.ammo_changed.connect(
		_update_ammo_ui
	)

	add_child(player)



func remove_player():

	if player:

		player.queue_free()
		await player.tree_exited

		player = null



#-------------------------------------------------
# GAME STATE
#-------------------------------------------------

func reset_game_state():

	total_score = 0
	day_fading = false

	ui.player_ui.update_score(total_score)
	ui.player_ui.show_ammo(0)



#-------------------------------------------------
# UI
#-------------------------------------------------

func setup_game_ui():

	main_menu_camera.enabled = false
	ui.main_menu.hide()
	ui.player_ui.show()



func _update_ammo_ui(curr_ammo):

	ui.player_ui.show_ammo(curr_ammo)



func _update_score(score):

	total_score += score

	ui.player_ui.update_score(total_score)



#-------------------------------------------------
# END GAME
#-------------------------------------------------

func _on_daylight_timer_timeout():

	ui.show_end_screen(total_score)

	await remove_player()
	await remove_level()



func _on_ui_manager_restart():

	await ui.fade_out()

	return_to_menu()

	await ui.fade_in()
