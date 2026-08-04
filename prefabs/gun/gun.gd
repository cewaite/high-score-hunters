class_name Gun extends Node2D

#@export var BULLET: PackedScene
signal ammo_changed(cur_ammo)

const EXPLOSION_PARTICLES = preload("uid://dh5nnsrxyiplx")
@export var shoot_particles: CPUParticles2D
@export var vapor_line: Line2D
@export var shot_sfx: AudioStreamPlayer
@export var reload_sfx: AudioStreamPlayer

@export var sprite: Sprite2D
@export var gun_hold_distance: float = 0.0
@export var ray_cast: RayCast2D
#@export var muzzle_marker: Marker2D
@export var fire_timer: Timer

@export var damage: int = 1
@export var max_ammo: int = 5
@export var fire_rate: float = 1.0

var curr_ammo: int = 0:
	set(value):
		curr_ammo = clampi(value, 0, max_ammo)
		ammo_changed.emit(curr_ammo)

func _ready():
	curr_ammo = max_ammo

func shoot(mouse_pos: Vector2):
	shot_sfx.play(0.1)
	shoot_particles.emitting = true

	var hit_position = trigger_ray()
	particles(hit_position)

	curr_ammo -= 1
	print_debug("You have ammo: ", curr_ammo)
	fire_timer.start(fire_rate)

func trigger_ray() -> Vector2:
	# Force raycast update immediately
	ray_cast.force_raycast_update()

	if ray_cast.is_colliding():
		var hit_object = ray_cast.get_collider()
		if hit_object.has_method("take_damage"):
			hit_object.take_damage(damage)
		return ray_cast.get_collision_point()
	return ray_cast.to_global(ray_cast.target_position)

func particles(hit_position: Vector2):
	if hit_position:
		var particles = EXPLOSION_PARTICLES.instantiate() as ExplosionParticles
		particles.global_position = hit_position
		particles.emitting = true
		get_tree().root.add_child(particles)
		vapor_line.points[1] = to_local(hit_position)
		vapor_line.modulate.a = 1.0
		var tween = create_tween()
		tween.tween_property(vapor_line, "modulate:a", 0.0, 0.1)

func can_shoot() -> bool:
	return curr_ammo > 0 and fire_timer.time_left <= 0.0

func reload(amount: int) -> int:
	reload_sfx.play()
	var space_left = max_ammo - curr_ammo
	var ammo_loaded = min(amount, space_left)
	curr_ammo += ammo_loaded
	var left_over = amount - ammo_loaded
	return left_over
