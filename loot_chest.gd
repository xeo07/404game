extends Node2D

@export var inventory_path: NodePath = NodePath("../Inventory")
@export var interact_distance: float = 90.0

@export var chest_texture_path: String = "res://assets/world/chest_world.png"
@export var chest_display_size: float = 64.0

@onready var inventory = get_node_or_null(inventory_path)

var rng := RandomNumberGenerator.new()
var message_label: Label

var loot_table := [
	{
		"id": "grass",
		"title": "Трава",
		"amount_min": 3,
		"amount_max": 8,
		"weight": 30
	},
	{
		"id": "wood",
		"title": "Дерево",
		"amount_min": 2,
		"amount_max": 6,
		"weight": 25
	},
	{
		"id": "stone",
		"title": "Камень",
		"amount_min": 2,
		"amount_max": 6,
		"weight": 25
	},
	{
		"id": "apple",
		"title": "Яблоко",
		"amount_min": 1,
		"amount_max": 3,
		"weight": 15
	},
	{
		"id": "sand",
		"title": "Песок",
		"amount_min": 2,
		"amount_max": 5,
		"weight": 14
	},
	{
		"id": "iron",
		"title": "Железо",
		"amount_min": 1,
		"amount_max": 3,
		"weight": 8
	},
	{
		"id": "gold",
		"title": "Золото",
		"amount_min": 1,
		"amount_max": 2,
		"weight": 4
	},
	{
		"id": "crystal",
		"title": "Кристалл",
		"amount_min": 1,
		"amount_max": 1,
		"weight": 2
	}
]

func _ready():
	rng.randomize()
	add_to_group("interactable")
	create_visual()

func create_visual():
	create_altar()

	if not try_create_chest_sprite():
		create_fallback_chest()

	create_message_label()

func create_altar():
	var altar = Polygon2D.new()
	altar.polygon = PackedVector2Array([
		Vector2(-42, -28),
		Vector2(42, -28),
		Vector2(42, 28),
		Vector2(-42, 28)
	])
	altar.color = Color(0.25, 0.25, 0.28)
	altar.z_index = 1
	add_child(altar)

func try_create_chest_sprite() -> bool:
	if not FileAccess.file_exists(chest_texture_path):
		return false

	var chest_texture = load(chest_texture_path)

	if chest_texture == null:
		return false

	var sprite = Sprite2D.new()
	sprite.texture = chest_texture
	sprite.position = Vector2(0, -6)
	sprite.z_index = 3
	add_child(sprite)

	var texture_size = chest_texture.get_size()

	if texture_size.x > 0 and texture_size.y > 0:
		var scale_x = chest_display_size / texture_size.x
		var scale_y = chest_display_size / texture_size.y
		var final_scale = min(scale_x, scale_y)
		sprite.scale = Vector2(final_scale, final_scale)

	return true

func create_fallback_chest():
	var chest = Polygon2D.new()
	chest.polygon = PackedVector2Array([
		Vector2(-24, -18),
		Vector2(24, -18),
		Vector2(24, 18),
		Vector2(-24, 18)
	])
	chest.color = Color(0.45, 0.23, 0.08)
	chest.position = Vector2(0, -4)
	chest.z_index = 2
	add_child(chest)

	var lock = Polygon2D.new()
	lock.polygon = PackedVector2Array([
		Vector2(-6, -6),
		Vector2(6, -6),
		Vector2(6, 6),
		Vector2(-6, 6)
	])
	lock.color = Color(1.0, 0.9, 0.1)
	lock.position = Vector2(0, 0)
	lock.z_index = 3
	add_child(lock)

func create_message_label():
	message_label = Label.new()
	message_label.text = ""
	message_label.position = Vector2(-110, -80)
	message_label.size = Vector2(220, 30)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(message_label)

func get_interaction_text() -> String:
	if inventory != null and inventory.get_total_item_count("key") > 0:
		return "E - открыть сундук"

	return "E - нужен ключ"

func interact(_player):
	if inventory == null:
		show_message("Нет Inventory")
		return

	if inventory.get_total_item_count("key") <= 0:
		show_message("Нужен ключ")
		return

	var loot = roll_loot()

	if not inventory.can_add_item(loot["id"], loot["amount"]):
		show_message("Нет места")
		return

	inventory.remove_item("key", 1)
	inventory.add_item(loot["id"], loot["title"], loot["amount"])

	show_message("Лут: " + loot["title"] + " x" + str(loot["amount"]))

func roll_loot() -> Dictionary:
	var total_weight := 0

	for item in loot_table:
		total_weight += int(item["weight"])

	var roll = rng.randi_range(1, total_weight)
	var current := 0

	for item in loot_table:
		current += int(item["weight"])

		if roll <= current:
			var amount = rng.randi_range(
				int(item["amount_min"]),
				int(item["amount_max"])
			)

			return {
				"id": item["id"],
				"title": item["title"],
				"amount": amount
			}

	return {
		"id": "grass",
		"title": "Трава",
		"amount": 1
	}

func show_message(text: String):
	if message_label == null:
		return

	message_label.text = text

	await get_tree().create_timer(1.5).timeout

	if message_label != null:
		message_label.text = ""
