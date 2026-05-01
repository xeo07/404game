extends Node2D

@export var map_half_size: int = 2000
@export var grass_spots_count: int = 0
@export var world_seed: int = 12345

func _ready():
	create_ground_details()

func create_ground_details():
	var rng = RandomNumberGenerator.new()
	rng.seed = world_seed

	var details = Node2D.new()
	details.name = "GroundDetails"
	add_child(details)

	for i in grass_spots_count:
		var spot = Polygon2D.new()

		var size = rng.randi_range(3, 8)

		spot.polygon = PackedVector2Array([
			Vector2(-size, -size),
			Vector2(size, -size),
			Vector2(size, size),
			Vector2(-size, size)
		])

		var green = rng.randf_range(0.35, 0.55)
		spot.color = Color(0.1, green, 0.1)

		spot.position = Vector2(
			rng.randi_range(-map_half_size, map_half_size),
			rng.randi_range(-map_half_size, map_half_size)
		)

		spot.rotation = rng.randf_range(0.0, 6.28)
		spot.z_index = -9

		details.add_child(spot)
