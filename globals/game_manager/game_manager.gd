class_name GameManager extends Node

const HUNTER_PLAYER = preload("uid://dldsbw87ydarb")
const FOREST_LEVEL_1_UNPACKED = preload("uid://bfk8n61exw5s")

@export var ui: UIManager
@export var main_menu_camera: Camera2D

@export var curr_level: Node2D

@export var player_spawn: Marker2D
var player: HunterPlayer

func _ready() -> void:
	SignalController.animal_death.connect(_update_score)
	ui.fade_in()

func _on_ui_manager_start() -> void:
	await ui.fade_out()
	
	# refresh level
	if curr_level:
		curr_level.queue_free()
		curr_level = FOREST_LEVEL_1_UNPACKED.instantiate() as ForestLevel
		player_spawn = curr_level.player_spawn
		add_child(curr_level)
	
	# disable menu camera and main menu
	main_menu_camera.enabled = false
	ui.main_menu.hide()
	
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

func _update_ammo_ui(curr_ammo):
	ui.player_ui.show_ammo(curr_ammo)

func _update_score(score):
	var curr_score = ui.player_ui.score_label.text.to_int()
	var new_score = curr_score + score
	ui.player_ui.update_score(new_score)
