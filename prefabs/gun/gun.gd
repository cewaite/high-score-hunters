class_name Gun extends Node2D

@export var BULLET: PackedScene

@export var sprite: Sprite2D
@export var gun_hold_distance: float = 0.0
@export var muzzle_marker: Marker2D

func shoot(mouse_pos: Vector2):
	var bullet = BULLET.instantiate() as Bullet
	bullet.global_position = muzzle_marker.global_position
	bullet.global_rotation = muzzle_marker.global_rotation
	bullet.direction = muzzle_marker.global_position.direction_to(mouse_pos).normalized()
	get_tree().root.add_child(bullet)
