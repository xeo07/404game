extends Control

@export var player_path: NodePath = NodePath("../../Player")
@export var chest_path: NodePath = NodePath("../../LootChest")

@export var map_half_size: float = 3600.0
@export var minimap_size: float = 160.0
@export var margin_right: float = 20.0
@export var margin_bottom: float = 60.0

var player
var chest

func _ready():
	visible = true
	call_deferred("_finish_ready")

func _finish_ready():
	player = get_node_or_null(player_path)
	chest = get_node_or_null(chest_path)

	size = Vector2(minimap_size, minimap_size)
	update_position()

	get_viewport().size_changed.connect(update_position)

func _process(_delta):
	queue_redraw()

func update_position():
	var screen_size = get_viewport().get_visible_rect().size

	position = Vector2(
		screen_size.x - minimap_size - margin_right,
		screen_size.y - minimap_size - margin_bottom
	)

func _draw():
	draw_biomes()
	draw_map_border()
	draw_chest()
	draw_base_markers()
	draw_player()

func draw_biomes():
	var rect = Rect2(Vector2.ZERO, Vector2(minimap_size, minimap_size))

	# Сейчас весь мир — травяной биом.
	draw_rect(rect, Color(0.08, 0.34, 0.08, 0.9), true)

	# Лёгкая сетка, чтобы миникарта не выглядела пустой.
	var grid_color = Color(1, 1, 1, 0.08)
	var grid_count := 4
	var step = minimap_size / grid_count

	for i in range(1, grid_count):
		var x = i * step
		var y = i * step

		draw_line(
			Vector2(x, 0),
			Vector2(x, minimap_size),
			grid_color,
			1.0
		)

		draw_line(
			Vector2(0, y),
			Vector2(minimap_size, y),
			grid_color,
			1.0
		)

func draw_map_border():
	var rect = Rect2(Vector2.ZERO, Vector2(minimap_size, minimap_size))

	draw_rect(rect, Color(0.02, 0.02, 0.02, 0.2), true)
	draw_rect(rect, Color(1, 1, 1, 0.85), false, 2.0)

func world_to_minimap(world_position: Vector2) -> Vector2:
	var normalized_x = (world_position.x + map_half_size) / (map_half_size * 2.0)
	var normalized_y = (world_position.y + map_half_size) / (map_half_size * 2.0)

	normalized_x = clamp(normalized_x, 0.0, 1.0)
	normalized_y = clamp(normalized_y, 0.0, 1.0)

	return Vector2(
		normalized_x * minimap_size,
		normalized_y * minimap_size
	)

func draw_player():
	if player == null:
		return

	var point = world_to_minimap(player.global_position)

	draw_circle(point, 5.0, Color(0.2, 0.65, 1.0))
	draw_circle(point, 8.0, Color(0.2, 0.65, 1.0, 0.28))

func draw_chest():
	if chest == null:
		return

	var point = world_to_minimap(chest.global_position)

	draw_circle(point, 5.0, Color(1.0, 0.85, 0.1))
	draw_circle(point, 8.0, Color(1.0, 0.85, 0.1, 0.28))

func draw_base_markers():
	# Позже кровать или база будет добавляться в группу "base_marker".
	# Тогда миникарта сама начнёт показывать базу.
	for marker in get_tree().get_nodes_in_group("base_marker"):
		if marker == null:
			continue

		var point = world_to_minimap(marker.global_position)

		draw_base_icon(point)

func draw_base_icon(point: Vector2):
	# Простой значок базы: маленький домик.
	var roof = PackedVector2Array([
		point + Vector2(-7, 1),
		point + Vector2(0, -7),
		point + Vector2(7, 1)
	])

	draw_polygon(roof, [Color(0.85, 0.95, 1.0)])

	var body_rect = Rect2(
		point + Vector2(-5, 1),
		Vector2(10, 8)
	)

	draw_rect(body_rect, Color(0.45, 0.75, 1.0), true)
