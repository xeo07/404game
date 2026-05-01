extends Node2D

@export var inventory_path: NodePath = NodePath("../Inventory")
@export var player_path: NodePath = NodePath("../Player")
@export var item_database_path: NodePath = NodePath("../ItemDatabase")

@export var drop_distance: float = 48.0

@onready var inventory = get_node_or_null(inventory_path)
@onready var player = get_node_or_null(player_path)
@onready var item_database = get_node_or_null(item_database_path)

var dropped_item_script = preload("res://dropped_item.gd")

func drop_one_from_slot(slot_index: int, direction: Vector2):
	if inventory == null:
		push_error("DropSystem не нашёл Inventory.")
		return

	if player == null:
		push_error("DropSystem не нашёл Player.")
		return

	var slot = inventory.get_slot(slot_index)

	if slot == null:
		return

	var item_id = slot["id"]
	var item_title = slot["title"]

	var removed = inventory.remove_from_slot(slot_index, 1)

	if not removed:
		return

	create_dropped_item(item_id, item_title, 1, direction)

func create_dropped_item(item_id: String, item_title: String, amount: int, direction: Vector2):
	if player == null:
		return

	if direction == Vector2.ZERO:
		direction = Vector2.DOWN

	var spawn_position = player.global_position + direction * drop_distance

	create_dropped_item_at_position(
		item_id,
		item_title,
		amount,
		spawn_position
	)

func create_dropped_item_at_position(item_id: String, item_title: String, amount: int, spawn_position: Vector2):
	var dropped_item = dropped_item_script.new()

	dropped_item.resource_id = item_id
	dropped_item.resource_title = item_title
	dropped_item.amount = amount

	if item_database != null:
		dropped_item.visual_color = item_database.get_color(item_id)
		dropped_item.icon_texture = item_database.get_icon(item_id)
	else:
		dropped_item.visual_color = Color(1, 1, 1)

	add_child(dropped_item)

	dropped_item.global_position = spawn_position
