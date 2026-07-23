class_name GunComponent extends Component

@export var gun: Gun
@export var gun_pivot: Marker2D

func get_component_name() -> StringName: 
	return "GunComponent"

func handle_aiming(mouse_pos: Vector2, delta: float):
	var mouse_direction = gun_pivot.global_position.direction_to(mouse_pos)
	gun.global_position = gun_pivot.global_position + mouse_direction * gun.gun_hold_distance
	
	if mouse_direction.x < 0:
		#gun.sprite.flip_v = true
		gun.scale.y = -1
	else:
		#gun.sprite.flip_v = false
		gun.scale.y = 1
	
	gun.show_behind_parent = mouse_direction.y < 0
	gun.look_at(mouse_pos)

func shoot(mouse_pos: Vector2):
	gun.shoot(mouse_pos)

func can_shoot() -> bool:
	return gun.can_shoot()

func reload(amount: int) -> int:
	return gun.reload(amount)
