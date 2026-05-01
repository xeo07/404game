extends Node2D

@export var world_seed: int = 12345
@export var map_half_size: int = 3500

@export var tree_count: int = 400
@export var stone_count: int = 293
@export var grass_count: int = 120
@export var apple_count: int = 77

var resource_script = preload("res://resource_node.gd")

func _ready():
	generate_world()

func generate_world():
	var rng = RandomNumberGenerator.new()
	rng.seed = world_seed

	create_resources(
		rng,
		"TreeGenerated",
		"wood",
		"Дерево",
		tree_count,
		3,
		Color(0.05, 0.35, 0.08),
		Vector2(36, 36),
		true,
		60.0
	)

	create_resources(
		rng,
		"StoneGenerated",
		"stone",
		"Камень",
		stone_count,
		3,
		Color(0.5, 0.5, 0.5),
		Vector2(32, 32),
		true,
		80.0
	)

	create_resources(
		rng,
		"GrassGenerated",
		"grass",
		"Трава",
		grass_count,
		1,
		Color(0.25, 0.8, 0.2),
		Vector2(24, 24),
		false,
		1.0
	)

	create_resources(
		rng,
		"AppleGenerated",
		"apple",
		"Яблоко",
		apple_count,
		1,
		Color(0.9, 0.05, 0.05),
		Vector2(20, 20),
		false,
		1.0
	)

func create_resources(
	rng: RandomNumberGenerator,
	node_name: String,
	resource_id: String,
	resource_title: String,
	count: int,
	amount: int,
	color: Color,
	size: Vector2,
	is_harvestable: bool,
	max_health: float
):
	var group_node = Node2D.new()
	group_node.name = node_name
	add_child(group_node)

	for i in range(count):
		var resource = resource_script.new()

		resource.resource_id = resource_id
		resource.resource_title = resource_title
		resource.is_harvestable = is_harvestable
		resource.max_health = max_health

		var half_x = size.x / 2
		var half_y = size.y / 2

		resource.polygon = PackedVector2Array([
			Vector2(-half_x, -half_y),
			Vector2(half_x, -half_y),
			Vector2(half_x, half_y),
			Vector2(-half_x, half_y)
		])

		resource.color = color
		resource.z_index = 1

		resource.position = Vector2(
			rng.randi_range(-map_half_size, map_half_size),
			rng.randi_range(-map_half_size, map_half_size)
		)

		group_node.add_child(resource)
