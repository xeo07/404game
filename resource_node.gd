extends Polygon2D

@export var resource_id: String = "grass"
@export var resource_title: String = "Трава"
@export var amount: int = 1
@export var collect_distance: float = 70.0

@export var is_harvestable: bool = false
@export var max_health: float = 30.0

var health: float
var icon_sprite: Sprite2D = null
var health_label: Label = null

func _ready():
	add_to_group("resource")

	health = max_health

	if is_harvestable:
		add_to_group("harvestable")

	call_deferred("setup_visual")

func setup_visual():
	var fallback_color = color
	color = Color(1, 1, 1, 0)

	var target_size = get_icon_target_size()

	if try_create_world_icon(target_size):
		if is_harvestable:
			create_health_label()
			update_health_label()
		return

	if resource_id == "wood":
		create_tree_visual()
	elif resource_id == "stone":
		create_stone_visual()
	elif resource_id == "grass":
		create_grass_visual()
	else:
		create_simple_visual(fallback_color)

	if is_harvestable:
		create_health_label()
		update_health_label()

func try_create_world_icon(target_size: float) -> bool:
	var main = get_tree().current_scene

	if main == null:
		return false

	var item_database = main.get_node_or_null("ItemDatabase")

	if item_database == null:
		return false

	if not item_database.has_method("get_world_icon"):
		return false

	var item_icon_texture = item_database.get_world_icon(resource_id)

	if item_icon_texture == null:
		return false

	icon_sprite = Sprite2D.new()
	icon_sprite.texture = item_icon_texture
	icon_sprite.z_index = 5
	add_child(icon_sprite)

	var texture_size = item_icon_texture.get_size()

	if texture_size.x > 0 and texture_size.y > 0:
		var scale_x = target_size / texture_size.x
		var scale_y = target_size / texture_size.y
		var final_scale = min(scale_x, scale_y)
		icon_sprite.scale = Vector2(final_scale, final_scale)

	return true

func get_icon_target_size() -> float:
	if resource_id == "wood":
		return 130.0

	if resource_id == "stone":
		return 90.0

	if resource_id == "grass":
		return 34.0

	if resource_id == "apple":
		return 30.0

	return 36.0

func create_tree_visual():
	var trunk = Polygon2D.new()
	trunk.polygon = PackedVector2Array([
		Vector2(-6, 0),
		Vector2(6, 0),
		Vector2(6, 24),
		Vector2(-6, 24)
	])
	trunk.color = Color(0.42, 0.22, 0.08)
	trunk.z_index = 1
	add_child(trunk)

	var leaves = Polygon2D.new()
	leaves.polygon = PackedVector2Array([
		Vector2(-24, -24),
		Vector2(24, -24),
		Vector2(24, 12),
		Vector2(-24, 12)
	])
	leaves.color = Color(0.05, 0.38, 0.1)
	leaves.z_index = 2
	add_child(leaves)

	var top = Polygon2D.new()
	top.polygon = PackedVector2Array([
		Vector2(-16, -40),
		Vector2(16, -40),
		Vector2(16, -18),
		Vector2(-16, -18)
	])
	top.color = Color(0.08, 0.48, 0.12)
	top.z_index = 3
	add_child(top)

func create_stone_visual():
	var stone = Polygon2D.new()
	stone.polygon = PackedVector2Array([
		Vector2(-18, -12),
		Vector2(12, -18),
		Vector2(22, 0),
		Vector2(10, 16),
		Vector2(-16, 14),
		Vector2(-24, -2)
	])
	stone.color = Color(0.5, 0.5, 0.5)
	stone.z_index = 2
	add_child(stone)

func create_grass_visual():
	var grass = Polygon2D.new()
	grass.polygon = PackedVector2Array([
		Vector2(-12, 10),
		Vector2(-6, -10),
		Vector2(0, 10),
		Vector2(6, -10),
		Vector2(12, 10)
	])
	grass.color = Color(0.25, 0.8, 0.2)
	grass.z_index = 2
	add_child(grass)

func create_simple_visual(fallback_color: Color):
	var fallback = Polygon2D.new()
	fallback.polygon = PackedVector2Array([
		Vector2(-10, -10),
		Vector2(10, -10),
		Vector2(10, 10),
		Vector2(-10, 10)
	])
	fallback.color = fallback_color
	fallback.z_index = 2
	add_child(fallback)

func create_health_label():
	health_label = Label.new()
	health_label.position = Vector2(-20, -58)
	health_label.size = Vector2(40, 20)
	health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	health_label.add_theme_font_size_override("font_size", 12)
	health_label.z_index = 10
	add_child(health_label)

func update_health_label():
	if health_label == null:
		return

	health_label.text = str(round(health))

func can_be_collected() -> bool:
	return not is_harvestable

func take_damage(damage: float):
	if not is_harvestable:
		return

	health -= damage

	if health < 0:
		health = 0

	update_health_label()
	flash_hit()

	if health <= 0:
		break_resource()

func flash_hit():
	modulate = Color(1.4, 1.4, 1.4, 1.0)

	await get_tree().create_timer(0.08).timeout

	if self != null:
		modulate = Color(1, 1, 1, 1)

func break_resource():
	drop_loot()
	queue_free()

func drop_loot():
	var main = get_tree().current_scene

	if main == null:
		return

	var drop_system = main.get_node_or_null("DropSystem")

	if drop_system == null:
		push_error("ResourceNode не нашёл DropSystem.")
		return

	drop_system.create_dropped_item_at_position(
		resource_id,
		resource_title,
		amount,
		global_position
	)

func collect() -> Dictionary:
	if is_harvestable:
		return {}

	queue_free()

	return {
		"id": resource_id,
		"title": resource_title,
		"amount": amount
	}
