extends Node2D

@export var inventory_path: NodePath = NodePath("../Inventory")
@export var player_path: NodePath = NodePath("../Player")

@export var grid_size: int = 32
@export var place_distance: float = 48.0

@onready var inventory = get_node_or_null(inventory_path)
@onready var player = get_node_or_null(player_path)

var buildable_block_script = preload("res://buildable_block.gd")

var buildable_items := {
	"wood_wall": {
		"name": "WoodWall",
		"title": "Деревянная стена",
		"color": Color(0.45, 0.23, 0.08),
		"health": 80.0
	},
	"stone_wall": {
		"name": "StoneWall",
		"title": "Каменная стена",
		"color": Color(0.45, 0.45, 0.45),
		"health": 140.0
	},
	"workbench": {
		"name": "Workbench",
		"title": "Верстак",
		"color": Color(0.55, 0.32, 0.12),
		"health": 120.0
	},
	"campfire": {
		"name": "Campfire",
		"title": "Костёр",
		"color": Color(0.806, 0.267, 0.0, 1.0),
		"health": 70.0
	},
	"bed": {
		"name": "Bed",
		"title": "Кровать",
		"color": Color(0.45, 0.65, 1.0),
		"health": 100.0
	},
	"storage_chest": {
		"name": "StorageChest",
		"title": "Сундук игрока",
		"color": Color(0.45, 0.23, 0.08),
		"health": 100.0
	},
	
	"sandbag": {
		"name": "Sandbag",
		"title": "Мешок с песком",
		"color": Color(0.75, 0.62, 0.35),
		"health": 60.0
	}
}

func place_selected_slot(slot_index: int, direction: Vector2):
	if inventory == null:
		push_error("BuildingSystem не нашёл Inventory.")
		return

	if player == null:
		push_error("BuildingSystem не нашёл Player.")
		return

	var slot = inventory.get_slot(slot_index)

	if slot == null:
		return

	var item_id = slot["id"]

	if not buildable_items.has(item_id):
		return

	var place_position = get_build_position(direction)

	if is_cell_occupied(place_position):
		print("Здесь уже стоит блок.")
		return

	place_buildable(item_id, place_position)
	inventory.remove_from_slot(slot_index, 1)

func get_build_position(direction: Vector2) -> Vector2:
	if direction == Vector2.ZERO:
		direction = Vector2.DOWN

	var place_position = player.global_position + direction * place_distance

	place_position.x = round(place_position.x / grid_size) * grid_size
	place_position.y = round(place_position.y / grid_size) * grid_size

	return place_position

func is_cell_occupied(place_position: Vector2) -> bool:
	for wall in get_tree().get_nodes_in_group("wall"):
		if wall == null:
			continue

		if wall.global_position.distance_to(place_position) < grid_size * 0.5:
			return true

	return false

func place_buildable(item_id: String, place_position: Vector2):
	var item_data = buildable_items[item_id]

	var block = buildable_block_script.new()
	block.name = item_data["name"]
	block.item_id = item_id
	block.item_title = item_data["title"]
	block.max_health = item_data["health"]

	add_child(block)

	block.global_position = place_position
	if item_id == "bed":
		block.add_to_group("base_marker")

	var visual = Polygon2D.new()
	visual.name = "Visual"
	visual.polygon = PackedVector2Array([
		Vector2(-16, -16),
		Vector2(16, -16),
		Vector2(16, 16),
		Vector2(-16, 16)
	])
	visual.color = item_data["color"]
	visual.z_index = 2
	block.add_child(visual)

	var collision = CollisionShape2D.new()
	var rectangle = RectangleShape2D.new()
	rectangle.size = Vector2(32, 32)
	collision.shape = rectangle
	block.add_child(collision)
