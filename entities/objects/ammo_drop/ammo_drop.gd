class_name AmmoDrop extends Node2D

@export var ammo: int = 5
var curr_ammo: int = ammo

func _on_pickp_area_2d_body_entered(body: Node2D) -> void:
	if body is HunterPlayer:
		var left_over = body.gun_comp.reload(curr_ammo)
		print_debug("picked up ", curr_ammo - left_over, " ammo")
		curr_ammo = left_over
	
	if curr_ammo <= 0:
		call_deferred("queue_free")
