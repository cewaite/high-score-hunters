class_name RabbitSpawner extends Area2D

const RABBIT = preload("uid://i4whm1eeq2yj")

@export var spawn_timer_min: float = 20.0
@export var spawn_timer_max: float = 30.0
@export var init_rabbits: int = 5
@export var continuous_spawn_flag: bool = true

var bush_areas: Array[Area2D] = []


func _ready() -> void:
	# Wait for physics so overlapping areas are populated
	await get_tree().process_frame
	await get_tree().physics_frame

	# Cache all bushes within the spawn area
	for area in get_overlapping_areas():
		if area.is_in_group("bush"):
			bush_areas.append(area)

	if bush_areas.is_empty():
		push_warning("RabbitSpawner: No bushes found in spawn area.")
		return

	# Spawn initial rabbits
	for i in init_rabbits:
		spawn_rabbit()

	# Begin spawning rabbits over time
	if continuous_spawn_flag:
		spawn_loop()


func spawn_loop() -> void:
	while true:
		await get_tree().create_timer(
			randf_range(spawn_timer_min, spawn_timer_max)
		).timeout

		spawn_rabbit()


func spawn_rabbit() -> void:
	if bush_areas.is_empty():
		return

	var bush = bush_areas.pick_random()
	var rabbit = RABBIT.instantiate() as Rabbit

	rabbit.global_position = bush.global_position
	get_tree().current_scene.add_child(rabbit)
