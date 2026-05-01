extends Control

@export var inventory_path: NodePath = NodePath("../../Inventory")
@export var item_database_path: NodePath = NodePath("../../ItemDatabase")

const SLOT_SIZE := 58
const SLOT_GAP := 8
const HOTBAR_BOTTOM_MARGIN := 24

var inventory
var item_database

var selected_slot_index: int = 0
var slot_views: Array = []

func _ready():
	visible = true
	call_deferred("_finish_ready")

func _finish_ready():
	inventory = get_node_or_null(inventory_path)
	item_database = get_node_or_null(item_database_path)

	if inventory == null:
		push_error("HotbarUI не нашёл Inventory.")
		return

	if item_database == null:
		push_error("HotbarUI не нашёл ItemDatabase.")
		return

	create_slots()
	update_hotbar_position()

	get_viewport().size_changed.connect(update_hotbar_position)
	inventory.changed.connect(update_from_inventory)

	update_from_inventory()

func create_slots():
	for child in get_children():
		child.queue_free()

	slot_views.clear()

	for i in range(inventory.slot_count):
		var slot_root = Control.new()
		slot_root.name = "Slot" + str(i + 1)
		slot_root.position = Vector2(i * (SLOT_SIZE + SLOT_GAP), 0)
		slot_root.size = Vector2(SLOT_SIZE, SLOT_SIZE)
		slot_root.clip_contents = true
		add_child(slot_root)

		var background = Panel.new()
		background.position = Vector2.ZERO
		background.size = Vector2(SLOT_SIZE, SLOT_SIZE)

		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.06, 0.06, 0.06, 0.9)
		style.border_color = Color(1, 1, 1, 0.85)
		style.set_border_width_all(2)
		style.corner_radius_top_left = 6
		style.corner_radius_top_right = 6
		style.corner_radius_bottom_left = 6
		style.corner_radius_bottom_right = 6

		background.add_theme_stylebox_override("panel", style)
		slot_root.add_child(background)

		var fallback_color = ColorRect.new()
		fallback_color.name = "FallbackColor"
		fallback_color.position = Vector2(12, 7)
		fallback_color.size = Vector2(34, 34)
		fallback_color.visible = false
		slot_root.add_child(fallback_color)

		var icon_texture = TextureRect.new()
		icon_texture.name = "IconTexture"
		icon_texture.position = Vector2(8, 5)
		icon_texture.size = Vector2(42, 38)
		icon_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_texture.visible = false
		slot_root.add_child(icon_texture)

		var short_label = Label.new()
		short_label.name = "ShortLabel"
		short_label.position = Vector2(0, 16)
		short_label.size = Vector2(SLOT_SIZE, 18)
		short_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		short_label.add_theme_font_size_override("font_size", 11)
		short_label.add_theme_color_override("font_color", Color(1, 1, 1))
		short_label.visible = false
		slot_root.add_child(short_label)

		var count_label = Label.new()
		count_label.name = "CountLabel"
		count_label.position = Vector2(24, 2)
		count_label.size = Vector2(30, 20)
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count_label.add_theme_font_size_override("font_size", 13)
		count_label.add_theme_color_override("font_color", Color(1, 1, 1))
		slot_root.add_child(count_label)

		var number_label = Label.new()
		number_label.name = "NumberLabel"
		number_label.text = str(i + 1)
		number_label.position = Vector2(0, 39)
		number_label.size = Vector2(SLOT_SIZE, 18)
		number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		number_label.add_theme_font_size_override("font_size", 12)
		number_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
		slot_root.add_child(number_label)

		slot_views.append({
			"icon_texture": icon_texture,
			"fallback_color": fallback_color,
			"short_label": short_label,
			"count_label": count_label,
			"background": background,
			"style": style
		})

func update_hotbar_position():
	if inventory == null:
		return

	var screen_size = get_viewport().get_visible_rect().size
	var total_width = inventory.slot_count * SLOT_SIZE + (inventory.slot_count - 1) * SLOT_GAP

	size = Vector2(total_width, SLOT_SIZE)

	position = Vector2(
		(screen_size.x - total_width) / 2,
		screen_size.y - SLOT_SIZE - HOTBAR_BOTTOM_MARGIN
	)

func set_selected_slot(index: int):
	selected_slot_index = index
	update_from_inventory()

func update_from_inventory():
	if inventory == null:
		return

	if item_database == null:
		return
		
	if slot_views.size() != inventory.slot_count:
		create_slots()
		update_hotbar_position()

	if slot_views.is_empty():
		return

	for i in range(slot_views.size()):
		var view = slot_views[i]
		var slot = inventory.get_slot(i)

		var icon_texture = view["icon_texture"]
		var fallback_color = view["fallback_color"]
		var short_label = view["short_label"]
		var count_label = view["count_label"]
		var background = view["background"]
		var style = view["style"]

		if i == selected_slot_index:
			style.border_color = Color(1.0, 0.9, 0.1, 1.0)
			style.set_border_width_all(4)
		else:
			style.border_color = Color(1, 1, 1, 0.85)
			style.set_border_width_all(2)

		background.add_theme_stylebox_override("panel", style)

		if slot == null:
			icon_texture.visible = false
			fallback_color.visible = false
			short_label.visible = false
			count_label.text = ""
			continue

		var item_id = slot["id"]
		var texture = item_database.get_icon(item_id)

		if texture != null:
			icon_texture.texture = texture
			icon_texture.visible = true
			fallback_color.visible = false
			short_label.visible = false
		else:
			icon_texture.visible = false
			fallback_color.visible = true
			fallback_color.color = item_database.get_color(item_id)

			short_label.visible = true
			short_label.text = item_database.get_short_name(item_id)

		count_label.text = str(slot["amount"])
