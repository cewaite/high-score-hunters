class_name UIManager extends CanvasLayer

signal start
signal resume
signal restart

@export var fade_effect: FadeEffect
@export var main_menu: MainMenu
@export var player_ui: PlayerUI
@export var pause_menu: PauseMenu
@export var end_screen: EndScreen

var curr_screen: Control

var captured_time_scale: float = Engine.time_scale

func _ready():
	curr_screen = main_menu

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		if curr_screen == player_ui:
			player_ui.hide()
			curr_screen = pause_menu
			#captured_time_scale = Engine.time_scale
			#Engine.time_scale = 0.0
			get_tree().paused = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			pause_menu.show()
		elif curr_screen == pause_menu:
			curr_screen = player_ui
			player_ui.show()
			#Engine.time_scale = captured_time_scale
			get_tree().paused = false
			Input.mouse_mode = Input.MOUSE_MODE_CONFINED
			pause_menu.hide()

func fade_in():
	await fade_effect.fade(0.0).finished

func fade_out():
	await fade_effect.fade(1.0).finished

func fade_out_dayend(fade_time: float):
	await fade_effect.fade(1.0, fade_time).finished
	

func _on_main_menu_start_game() -> void:
	curr_screen = player_ui
	start.emit()

func _on_pause_menu_resume_game() -> void:
	curr_screen = player_ui
	player_ui.show()
	Engine.time_scale = captured_time_scale
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED
	pause_menu.hide()
	resume.emit()

func _on_end_screen_restart_game() -> void:
	restart.emit()

func show_end_screen(final_score):
	curr_screen.hide()
	curr_screen = end_screen
	end_screen.final_score_label.text = str(final_score)
	curr_screen.show()

func reset_screens():
	main_menu.show()
	if curr_screen:
		curr_screen.hide()
	curr_screen = main_menu
