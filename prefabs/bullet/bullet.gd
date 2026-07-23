class_name Bullet extends CharacterBody2D

@export var speed: float = 800.0
var direction: Vector2

func _ready() -> void:
	velocity = direction.normalized() * speed

func _physics_process(delta: float) -> void:
	move_and_slide()
	detect_collision()

func detect_collision():
	if get_slide_collision_count() > 0 :
		call_deferred("queue_free")

func _on_hitbox_area_entered(area: Area2D) -> void:
	print_debug(area.name)
	if area is HurtBox:
		call_deferred("queue_free")
