class_name PlayerCamera extends Camera2D

@export var player: CharacterBody2D
@export var shift_distance: float = 50.0  # How far the camera shifts
@export var mouse_range := 300.0           # distance required to reach max shift_distance
@export var smooth_speed: float = 5.0       # How fast the camera moves

func shift_camera_towards_mouse(mouse_pos: Vector2, delta: float) -> void:
	if not player:
		assert(player, "%s should have a player assigned." % self.get_path())
		return
	
	# Calculate target offset (shift distance normalized)
	var mouse_direction = player.global_position.direction_to(mouse_pos)
	
	# Calculate mouse distance from player, mapping it over a longer range
	# Ex. Mouse 250 px away → camera offset = 50 (with mouse_range = 500, shift_distance = 100)
	# Mouse_distance / mouse_range giving us 0% to 100% of the range, then 0.0 and 1.0 min/max to normalize this.e
	# * shift_distacne to get that percentage of the max offset range
	var mouse_distance = player.global_position.distance_to(mouse_pos)
	var offset_amount = clamp(mouse_distance / mouse_range, 0.0, 1.0) * shift_distance

	var target_offset = mouse_direction * offset_amount

	offset = offset.lerp(target_offset, smooth_speed * delta)
