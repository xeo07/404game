extends Node2D

@export var ground_texture_path: String = "res://assets/world/ground.png"
@export var map_half_size: int = 3800
@export var tile_size: int = 128

func _ready():
	create_ground_texture()

func create_ground_texture():
	if not FileAccess.file_exists(ground_texture_path):
		push_error("Не найдена текстура земли: " + ground_texture_path)
		return

	var texture = load(ground_texture_path)

	for x in range(-map_half_size, map_half_size + tile_size, tile_size):
		for y in range(-map_half_size, map_half_size + tile_size, tile_size):
			var tile = Sprite2D.new()
			tile.texture = texture
			tile.position = Vector2(x, y)
			tile.z_index = -9

			var texture_size = texture.get_size()

			if texture_size.x > 0 and texture_size.y > 0:
				tile.scale = Vector2(
					float(tile_size) / texture_size.x,
					float(tile_size) / texture_size.y
				)

			add_child(tile)
