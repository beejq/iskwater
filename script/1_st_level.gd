extends Node2D

@export var mosquito_scene: PackedScene
@export var spawn_interval_min: float = 2.0 # minimum seconds between spawns
@export var spawn_interval_max: float = 5.0 # maximum seconds between spawns
@export var spawn_area_size: Vector2 = Vector2(500, 500) # size of spawn area
@export var player_path: NodePath # Drag your player node here in the editor
@export var spawn_distance: float = 200.0 # How far from the player can they spawn

var spawn_timer: float = 0.0

func _ready():
	_reset_spawn_timer()

func _process(delta):
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_mosquito()
		_reset_spawn_timer()

func spawn_mosquito():
	var mosquito = mosquito_scene.instantiate()
	
	# Get the player position
	var player = get_node(player_path)
	if not player:
		return

	# Random angle and distance around the player
	var angle = randf_range(0, TAU) # TAU = 2*PI, full circle
	var distance = randf_range(50, spawn_distance) # Random distance between 50-200 pixels away
	var offset = Vector2(cos(angle), sin(angle)) * distance

	mosquito.position = player.position + offset
	add_child(mosquito)

func _reset_spawn_timer():
	spawn_timer = randf_range(spawn_interval_min, spawn_interval_max)
