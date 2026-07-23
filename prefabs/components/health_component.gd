class_name HealthComponent extends Component

func get_component_name() -> StringName: 
	return "HealthComponent"

@export var parent: Node2D
@export var max_health: int = 1
var curr_health: int

func _ready():
	super()
	curr_health = max_health

func take_damage(damage):
	if curr_health > 0:
		curr_health -= damage
	
	if curr_health <= 0:
		die()

func restore_health():
	curr_health = max_health

func heal(val):
	curr_health = min(curr_health + val, max_health)

func die():
	if parent:
		if parent.has_method("die"):
			parent.die()
		else:
			parent.call_deferred("queue_free")
	elif owner and owner.has_method("die"):
		owner.die()
