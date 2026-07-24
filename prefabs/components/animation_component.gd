class_name AnimationComponent extends Component

@export var parent: CharacterBody2D
@export var animated_sprite: AnimatedSprite2D


var is_dead := false
var current_animation: String = ""


func _ready():
	if not parent:
		push_error("AnimationComponent requires a Deer parent")
		return

	play_animation("idle")


func _process(_delta):
	if is_dead:
		return

	update_animation()

func update_animation():

	match parent.curr_state:

		Deer.ANIMAL_STATE.IDLE:
			play_animation("idle")

		Deer.ANIMAL_STATE.WANDER:
			play_animation("walk")

		Deer.ANIMAL_STATE.FLEE:
			play_animation("flee")



func play_animation(animation_name: String):

	if current_animation == animation_name:
		return

	current_animation = animation_name

	if animated_sprite.animation != animation_name:
		animated_sprite.play(animation_name)



func play_death():

	if is_dead:
		return

	is_dead = true
	current_animation = "die"

	animated_sprite.play("die")

	# Optional:
	# wait until death animation finishes before removing deer
	await animated_sprite.animation_finished

	parent.queue_free()


func update_direction(direction: Vector2):
	if abs(direction.x) > 0.1:
		animated_sprite.flip_h = direction.x < 0

func get_component_name() -> StringName:
	return "AnimationComponent"
