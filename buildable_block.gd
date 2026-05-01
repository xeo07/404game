extends StaticBody2D

@export var item_id: String = "wood_wall"
@export var item_title: String = "Деревянная стена"
@export var max_health: float = 80.0
@export var interact_distance: float = 90.0

@export var chest_slot_count: int = 8
@export var max_stack: int = 50

var health: float
var chest_slots: Array = []

var campfire_light: PointLight2D
var message_label: Label

@onready var visual = get_node_or_null("Visual")

func _ready():
	add_to_group("wall")
	add_to_group("breakable_block")

	health = max_health

	if item_id == "bed":
		add_to_group("base_marker")

	if item_id == "workbench":
		add_to_group("interactable")

	if item_id == "storage_chest":
		add_to_group("interactable")
		setup_chest_slots()

	if item_id == "campfire":
		add_to_group("interactable")
		create_campfire_visual()
		create_campfire_light()

	create_message_label()

func _process(_delta):
	if item_id != "campfire":
		return

	if campfire_light == null:
		return

	var t = Time.get_ticks_msec() * 0.001
	var flicker = 1.0 + sin(t * 7.0) * 0.04 + sin(t * 11.0) * 0.025
	campfire_light.energy = 0.95 * flicker

func setup_chest_slots():
	chest_slots.clear()

	for i in range(chest_slot_count):
		chest_slots.append(null)

func create_message_label():
	message_label = Label.new()
	message_label.text = ""
	message_label.position = Vector2(-90, -62)
	message_label.size = Vector2(180, 26)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.z_index = 20
	add_child(message_label)

func create_campfire_visual():
	if visual != null:
		visual.visible = false

	var stones = Polygon2D.new()
	stones.name = "CampfireStones"
	stones.polygon = PackedVector2Array([
		Vector2(-18, 8),
		Vector2(-8, -2),
		Vector2(0, 6),
		Vector2(9, -2),
		Vector2(18, 8),
		Vector2(10, 16),
		Vector2(-10, 16)
	])
	stones.color = Color(0.35, 0.35, 0.35)
	stones.z_index = 2
	add_child(stones)

	var flame_back = Polygon2D.new()
	flame_back.name = "FlameBack"
	flame_back.polygon = PackedVector2Array([
		Vector2(-12, 8),
		Vector2(0, -24),
		Vector2(12, 8)
	])
	flame_back.color = Color(1.0, 0.25, 0.02)
	flame_back.z_index = 4
	add_child(flame_back)

	var flame_front = Polygon2D.new()
	flame_front.name = "FlameFront"
	flame_front.polygon = PackedVector2Array([
		Vector2(-7, 9),
		Vector2(0, -12),
		Vector2(7, 9)
	])
	flame_front.color = Color(1.0, 0.9, 0.15)
	flame_front.z_index = 5
	add_child(flame_front)

func create_campfire_light():
	if campfire_light != null:
		campfire_light.queue_free()

	var size := 256
	var image = Image.create(size, size, false, Image.FORMAT_RGBA8)

	var center = Vector2(size / 2.0, size / 2.0)
	var radius = 92.0

	for y in range(size):
		for x in range(size):
			var p = Vector2(x, y)
			var dist = p.distance_to(center)

			if dist > radius:
				image.set_pixel(x, y, Color(0, 0, 0, 0))
			else:
				var t = dist / radius
				var alpha = pow(1.0 - t, 2.4) * 0.9

				var color = Color(
					1.0,
					0.72,
					0.35,
					alpha
				)

				image.set_pixel(x, y, color)

	var texture = ImageTexture.create_from_image(image)

	campfire_light = PointLight2D.new()
	campfire_light.name = "CampfireLight"
	campfire_light.texture = texture
	campfire_light.energy = 0.95
	campfire_light.texture_scale = 1.0
	campfire_light.color = Color(1.0, 0.82, 0.55)
	campfire_light.position = Vector2(0, 0)
	campfire_light.z_index = 1
	add_child(campfire_light)
	
func get_interaction_text() -> String:
	if item_id == "workbench":
		return "E - открыть верстак"

	if item_id == "bed":
		return "База / точка возрождения"

	if item_id == "storage_chest":
		return "E - открыть сундук"

	if item_id == "campfire":
		return "E - приготовить мясо"

	return ""

func interact(_player):
	if item_id == "workbench":
		open_workbench()
		return

	if item_id == "storage_chest":
		open_storage_chest()
		return

	if item_id == "campfire":
		cook_meat()
		return

func open_workbench():
	var main = get_tree().current_scene

	if main == null:
		return

	var crafting_ui = main.get_node_or_null("CanvasLayer/CraftingUI")

	if crafting_ui == null:
		push_error("Верстак не нашёл CraftingUI.")
		return

	crafting_ui.open_workbench_mode()

func open_storage_chest():
	var main = get_tree().current_scene

	if main == null:
		return

	var chest_ui = main.get_node_or_null("CanvasLayer/ChestUI")

	if chest_ui == null:
		push_error("Сундук не нашёл CanvasLayer/ChestUI.")
		return

	chest_ui.open_chest(self)

func cook_meat():
	var main = get_tree().current_scene

	if main == null:
		return

	var inventory = main.get_node_or_null("Inventory")

	if inventory == null:
		show_message("Нет Inventory")
		return

	if inventory.get_total_item_count("meat") <= 0:
		show_message("Нужно сырое мясо")
		return

	inventory.remove_item("meat", 1)

	var added = inventory.add_item("cooked_meat", "Жареное мясо", 1)

	if not added:
		inventory.add_item("meat", "Мясо", 1)
		show_message("Нет места")
		return

	show_message("Мясо приготовлено")

func show_message(text: String):
	if message_label == null:
		return

	message_label.text = text

	await get_tree().create_timer(1.4).timeout

	if message_label != null:
		message_label.text = ""

func get_chest_slot(index: int):
	if index < 0 or index >= chest_slots.size():
		return null

	return chest_slots[index]

func can_add_item_to_chest(item_id_to_add: String, amount: int) -> bool:
	var remaining = amount

	for slot in chest_slots:
		if slot != null and slot["id"] == item_id_to_add:
			var free_space = max_stack - int(slot["amount"])
			remaining -= free_space

			if remaining <= 0:
				return true

	for slot in chest_slots:
		if slot == null:
			remaining -= max_stack

			if remaining <= 0:
				return true

	return false

func add_item_to_chest(item_id_to_add: String, item_title_to_add: String, amount: int) -> bool:
	if not can_add_item_to_chest(item_id_to_add, amount):
		return false

	var remaining = amount

	for i in range(chest_slots.size()):
		var slot = chest_slots[i]

		if slot != null and slot["id"] == item_id_to_add and slot["amount"] < max_stack:
			var free_space = max_stack - int(slot["amount"])
			var amount_to_add = min(remaining, free_space)

			slot["amount"] += amount_to_add
			chest_slots[i] = slot

			remaining -= amount_to_add

			if remaining <= 0:
				break

	for i in range(chest_slots.size()):
		if remaining <= 0:
			break

		if chest_slots[i] == null:
			var amount_to_add = min(remaining, max_stack)

			chest_slots[i] = {
				"id": item_id_to_add,
				"title": item_title_to_add,
				"amount": amount_to_add
			}

			remaining -= amount_to_add

	return true

func remove_from_chest_slot(index: int, amount: int) -> bool:
	if index < 0 or index >= chest_slots.size():
		return false

	var slot = chest_slots[index]

	if slot == null:
		return false

	if slot["amount"] < amount:
		return false

	slot["amount"] -= amount

	if slot["amount"] <= 0:
		chest_slots[index] = null
	else:
		chest_slots[index] = slot

	return true

func take_damage(amount: float):
	health -= amount

	if health < 0:
		health = 0

	flash_hit()

	if health <= 0:
		break_block()

func flash_hit():
	if visual == null:
		return

	visual.modulate = Color(1.5, 1.5, 1.5, 1.0)

	await get_tree().create_timer(0.08).timeout

	if visual != null:
		visual.modulate = Color(1, 1, 1, 1)

func break_block():
	if item_id == "storage_chest":
		drop_chest_contents()

	drop_self()
	queue_free()

func drop_chest_contents():
	var main = get_tree().current_scene

	if main == null:
		return

	var drop_system = main.get_node_or_null("DropSystem")

	if drop_system == null:
		return

	var rng = RandomNumberGenerator.new()
	rng.randomize()

	for slot in chest_slots:
		if slot == null:
			continue

		var offset = Vector2(
			rng.randi_range(-24, 24),
			rng.randi_range(-24, 24)
		)

		drop_system.create_dropped_item_at_position(
			slot["id"],
			slot["title"],
			slot["amount"],
			global_position + offset
		)

func drop_self():
	var main = get_tree().current_scene

	if main == null:
		return

	var drop_system = main.get_node_or_null("DropSystem")

	if drop_system == null:
		return

	drop_system.create_dropped_item_at_position(
		item_id,
		item_title,
		1,
		global_position
	)
