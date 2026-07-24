class_name GameManager extends Node

const HUNTER_PLAYER = preload("uid://dldsbw87ydarb")
const FOREST_LEVEL_1_UNPACKED = preload("uid://bfk8n61exw5s")

@export var ui: UIManager
@export var main_menu_camera: Camera2D

@export var curr_level: Node2D

@export var player_spawn: Marker2D
var player: HunterPlayer

@export var daylight_timer: Timer
@export var daylight_fade_time: float = 10.0
var day_fading: bool = false

var total_score: int = 0

func _ready() -> void:
	SignalController.animal_death.connect(_update_score)
	ui.fade_in()

func _physics_process(delta: float) -> void:
	if not daylight_timer.is_stopped():
		ui.player_ui.update_timer(daylight_timer.time_left)
		if daylight_timer.time_left <= daylight_fade_time and not day_fading:
			day_fading = true
			ui.fade_out_dayend(daylight_fade_time)

func _on_ui_manager_start() -> void:
	await ui.fade_in()
	ui.fade_effect.show()

	await ui.fade_out()

	start_game()

	await ui.fade_in()

func start_game() -> void:
	day_fading = false
	total_score = 0
	
	# Reset UI
	ui.player_ui.update_score(total_score)
	ui.player_ui.show_ammo(0)

	curr_level = FOREST_LEVEL_1_UNPACKED.instantiate() as ForestLevel
	add_child(curr_level)
	player_spawn = curr_level.player_spawn
	
	# disable menu camera and main menu
	main_menu_camera.enabled = false
	ui.main_menu.hide()
	
	# Remove old player
	if player:
		player.queue_free()
		await player.tree_exited
	
	# add player
	player = HUNTER_PLAYER.instantiate() as HunterPlayer
	player.global_position = player_spawn.global_position
	player.gun_comp.gun.ammo_changed.connect(_update_ammo_ui)
	add_child(player)
	
	# Show and update playerUI
	ui.player_ui.show()
	# Not really necessary for POC, assuming we start with 5 full rounds
	#ui.player_ui.show_ammo(player.gun_comp.get_curr_ammo())
	
	await ui.fade_in()
	daylight_timer.start()

func _update_ammo_ui(curr_ammo):
	ui.player_ui.show_ammo(curr_ammo)

func _update_score(score):
	var curr_score = ui.player_ui.score_label.text.to_int()
	var new_score = curr_score + score
	total_score = new_score
	ui.player_ui.update_score(new_score)


func _on_daylight_timer_timeout() -> void:
	ui.fade_out_dayend(daylight_fade_time)
	ui.show_end_screen(total_score)
	if curr_level:
		curr_level.queue_free()
	if player:
		player.queue_free()

func _on_ui_manager_restart() -> void:
	# Remove player
	if player:
		player.queue_free()
		await player.tree_exited
		player = null

	# Remove gameplay level
	if curr_level:
		var old_level = curr_level
		old_level.queue_free()
		await old_level.tree_exited
		curr_level = null

	ui.reset_screens()

	curr_level = FOREST_LEVEL_1_UNPACKED.instantiate() as ForestLevel
	add_child(curr_level)

	main_menu_camera.enabled = true
	
	await ui.fade_in()
	ui.fade_effect.hide()
