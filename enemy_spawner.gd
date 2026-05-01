extends Node2D

@export var world_seed: int = 45234
@export var map_half_size: int = 3300
@export var enemy_count: int = 33
@export var min_distance_from_player: float = 350.0

@export var player_path: NodePath = NodePath("../Player")

@onready var player = get_node_or_null(player_path)

var enemy_scene = preload("res://scenes/enemy.tscn")

func _ready():
	call_deferred("spawn_enemies")

func spawn_enemies():
	if player == null:
		push_error("EnemySpawner не нашёл Player.")
		return

	var rng = RandomNumberGenerator.new()
	rng.seed = world_seed + 777

	var spawned := 0
	var attempts := 0
	var max_attempts := enemy_count * 20

	while spawned < enemy_count and attempts < max_attempts:
		attempts += 1

		var spawn_position = Vector2(
			rng.randi_range(-map_half_size, map_half_size),
			rng.randi_range(-map_half_size, map_half_size)
		)

		var distance_to_player = spawn_position.distance_to(player.global_position)

		if distance_to_player < min_distance_from_player:
			continue

		create_enemy(spawn_position)
		spawned += 1

func create_enemy(spawn_position: Vector2):
	var enemy = enemy_scene.instantiate()

	enemy.name = "EnemyGenerated"

	add_child(enemy)

	enemy.global_position = spawn_position
