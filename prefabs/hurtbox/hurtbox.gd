class_name HurtBox extends Area2D

const BLOOD_PARTICLES = preload("uid://cgcnorbgropwi")

@export var collider: CollisionShape2D
@export var health_comp: HealthComponent

var collider_disabled: bool = false

func _ready():
	assert(health_comp, "%s should have a HealthComponent attached" % self.get_path())

func _on_area_entered(hitbox: HitBox):
	print_debug(owner.name + " took " + str(hitbox.damage) + " damage from " + hitbox.name)
	if health_comp.has_method("take_damage") and owner != hitbox.owner:
		health_comp.take_damage(hitbox.damage)

func take_damage(damage):
	if health_comp.has_method("take_damage"):
		health_comp.take_damage(damage)
		
		spawn_blood()

func spawn_blood():
	var particles = BLOOD_PARTICLES.instantiate() as BloodParticles
	particles.global_position = global_position
	particles.emitting = true
	add_child(particles)

func disable_collider():
	collider_disabled = true
	collider.set_deferred("disabled", true)

func enable_collider():
	collider_disabled = false
	collider.set_deferred("disabled", false)
