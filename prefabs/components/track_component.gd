class_name TrackComponent extends Node2D

@export var parent: CharacterBody2D

@export var left_foot: Marker2D
@export var right_foot: Marker2D
@export var track_distance := 20.0
@export var track_spawn_distance := 800.0

@export var TRACK: PackedScene

var curr_foot: Marker2D

var distance_since_track := 0.0
var last_position: Vector2

var game_manager: GameManager

func _ready():
	game_manager = get_tree().get_first_node_in_group("game_manager")
	curr_foot = left_foot


func place_track(direction: Vector2):
	var player = game_manager.player as HunterPlayer

	# Spawn tracks if player is null (main menu) or if wihtin certain distance to player
	if player == null:
		spawn_tracks(direction)
	elif global_position.distance_squared_to(player.global_position) < track_spawn_distance * track_spawn_distance:
		spawn_tracks(direction)

func spawn_tracks(direction: Vector2):
	var distance_moved = parent.global_position.distance_to(last_position)
	distance_since_track += distance_moved
	last_position = parent.global_position

	if distance_since_track < track_distance:
		return

	distance_since_track = 0.0

	var track = TRACK.instantiate() as Track

	var level = get_tree().get_first_node_in_group("level")
	level.add_child(track)
	track.global_position = curr_foot.global_position
	track.rotation = direction.angle() + PI / 2

	curr_foot = right_foot if curr_foot == left_foot else left_foot
