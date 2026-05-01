extends Node2D

@export var world_seed: int = 12345
@export var map_half_size: int = 3200
@export var rabbit_count: int = 50
@export var boar_count: int = 25
@export var min_distance_from_player: float = 180

@export var player_path: NodePath = NodePath("../Player")

@onready var player = get_node_or_null(player_path)

var animal_script = preload("res://animal.gd")

func _ready():
	call_deferred("spawn_animals")

func spawn_animals():
	if player == null:
		push_error("AnimalSpawner не нашёл Player.")
		return

	var rng = RandomNumberGenerator.new()
	rng.seed = world_seed + 202

	spawn_group(
		rng,
		"rabbit",
		"Кролик",
		rabbit_count,
		25.0,
		90.0,
		40.0,
		1,
		0.15,
		Color(0.85, 0.85, 0.75),
		"res://assets/world/rabbit_world.png"
	)

	spawn_group(
		rng,
		"boar",
		"Кабан",
		boar_count,
		60.0,
		75.0,
		30.0,
		2,
		0.7,
		Color(0.45, 0.25, 0.12),
		"res://assets/world/boar_world.png"
	)

func spawn_group(
	rng: RandomNumberGenerator,
	animal_id: String,
	animal_title: String,
	count: int,
	max_health: float,
	speed: float,
	wander_speed: float,
	meat_drop: int,
	leather_drop_chance: float,
	visual_color: Color,
	texture_path: String
):
	var spawned := 0
	var attempts := 0
	var max_attempts := count * 25

	while spawned < count and attempts < max_attempts:
		attempts += 1

		var spawn_position = Vector2(
			rng.randi_range(-map_half_size, map_half_size),
			rng.randi_range(-map_half_size, map_half_size)
		)

		if spawn_position.distance_to(player.global_position) < min_distance_from_player:
			continue

		create_animal(
			spawn_position,
			animal_id,
			animal_title,
			max_health,
			speed,
			wander_speed,
			meat_drop,
			leather_drop_chance,
			visual_color,
			texture_path
		)

		spawned += 1

func create_animal(
	spawn_position: Vector2,
	animal_id: String,
	animal_title: String,
	max_health: float,
	speed: float,
	wander_speed: float,
	meat_drop: int,
	leather_drop_chance: float,
	visual_color: Color,
	texture_path: String
):
	var animal = animal_script.new()

	animal.name = animal_title
	animal.animal_id = animal_id
	animal.animal_title = animal_title
	animal.max_health = max_health
	animal.speed = speed
	animal.wander_speed = wander_speed
	animal.meat_drop = meat_drop
	animal.leather_drop_chance = leather_drop_chance
	animal.visual_color = visual_color
	animal.texture_path = texture_path

	add_child(animal)

	animal.global_position = spawn_position
