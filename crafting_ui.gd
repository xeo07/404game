extends Control

@export var crafting_system_path: NodePath = NodePath("../../CraftingSystem")
@export var inventory_path: NodePath = NodePath("../../Inventory")

var crafting_system
var inventory

var panel: Panel
var title_label: Label
var hint_label: Label
var message_label: Label

var tab_bar: HBoxContainer
var scroll: ScrollContainer
var recipe_list: VBoxContainer

var recipe_buttons := {}
var tab_buttons := {}

var current_mode: String = "basic"
var current_category: String = "home"

var category_order := [
	"home",
	"food",
	"weapons",
	"defense",
	"magic",
	"resources"
]

func _ready():
	visible = false
	call_deferred("_finish_ready")

func _finish_ready():
	crafting_system = get_node_or_null(crafting_system_path)
	inventory = get_node_or_null(inventory_path)

	if crafting_system == null:
		push_error("CraftingUI не нашёл CraftingSystem.")
		return

	if inventory == null:
		push_error("CraftingUI не нашёл Inventory.")
		return

	create_ui()

	inventory.changed.connect(update_recipes)
	crafting_system.crafted.connect(_on_crafted)
	crafting_system.craft_failed.connect(_on_craft_failed)
	get_viewport().size_changed.connect(update_position)

	open_basic_mode()
	close()

func create_ui():
	panel = Panel.new()
	panel.size = Vector2(560, 540)
	add_child(panel)

	title_label = Label.new()
	title_label.text = "КРАФТ"
	title_label.position = Vector2(0, 14)
	title_label.size = Vector2(560, 36)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 26)
	panel.add_child(title_label)

	hint_label = Label.new()
	hint_label.text = ""
	hint_label.position = Vector2(0, 50)
	hint_label.size = Vector2(560, 24)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(hint_label)

	tab_bar = HBoxContainer.new()
	tab_bar.position = Vector2(20, 82)
	tab_bar.size = Vector2(520, 34)
	tab_bar.add_theme_constant_override("separation", 6)
	panel.add_child(tab_bar)

	scroll = ScrollContainer.new()
	scroll.position = Vector2(30, 130)
	scroll.size = Vector2(500, 345)
	panel.add_child(scroll)

	recipe_list = VBoxContainer.new()
	recipe_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	recipe_list.add_theme_constant_override("separation", 8)
	scroll.add_child(recipe_list)

	message_label = Label.new()
	message_label.text = ""
	message_label.position = Vector2(0, 492)
	message_label.size = Vector2(560, 30)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(message_label)

	create_tab_buttons()

func create_tab_buttons():
	for child in tab_bar.get_children():
		child.queue_free()

	tab_buttons.clear()

	for category_id in category_order:
		var button = Button.new()
		button.text = crafting_system.categories.get(category_id, category_id)
		button.custom_minimum_size = Vector2(78, 32)
		button.pressed.connect(_on_tab_pressed.bind(category_id))
		tab_bar.add_child(button)

		tab_buttons[category_id] = button

func clear_recipe_buttons():
	if recipe_list == null:
		return

	for child in recipe_list.get_children():
		child.queue_free()

	recipe_buttons.clear()

func create_recipe_buttons(recipe_ids: Array):
	clear_recipe_buttons()

	for recipe_id in recipe_ids:
		if not crafting_system.recipes.has(recipe_id):
			continue

		var button = Button.new()
		button.custom_minimum_size = Vector2(470, 64)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_on_recipe_pressed.bind(recipe_id))
		recipe_list.add_child(button)

		recipe_buttons[recipe_id] = button

func update_position():
	var screen_size = get_viewport().get_visible_rect().size

	position = Vector2(
		(screen_size.x - 560) / 2,
		(screen_size.y - 540) / 2
	)

func toggle():
	if visible:
		close()
	else:
		open_basic_mode()

func open_basic_mode():
	current_mode = "basic"
	visible = true

	if title_label != null:
		title_label.text = "РУЧНОЙ КРАФТ"

	if hint_label != null:
		hint_label.text = "C - закрыть | Верстак открывается через E рядом с ним"

	if message_label != null:
		message_label.text = ""

	if tab_bar != null:
		tab_bar.visible = false

	var recipe_ids = crafting_system.get_recipes_for_station("basic")
	create_recipe_buttons(recipe_ids)
	update_recipes()
	update_position()

func open_workbench_mode():
	current_mode = "workbench"
	current_category = "home"
	visible = true

	if title_label != null:
		title_label.text = "ВЕРСТАК"

	if hint_label != null:
		hint_label.text = "C - закрыть"

	if message_label != null:
		message_label.text = "Вкладка: Дом"

	if tab_bar != null:
		tab_bar.visible = true

	show_category(current_category)
	update_position()

func show_category(category_id: String):
	current_category = category_id

	var category_title = crafting_system.categories.get(category_id, category_id)

	if message_label != null:
		message_label.text = "Вкладка: " + category_title

	for id in tab_buttons.keys():
		var button = tab_buttons[id]

		if button == null:
			continue

		button.disabled = id == current_category

	var recipe_ids = crafting_system.get_recipes_for_category(category_id)
	create_recipe_buttons(recipe_ids)
	update_recipes()

func close():
	visible = false

func update_recipes():
	if crafting_system == null:
		return

	for recipe_id in recipe_buttons.keys():
		var button = recipe_buttons[recipe_id]

		if button == null:
			continue

		button.text = crafting_system.get_recipe_text(recipe_id)
		button.disabled = not crafting_system.can_craft(recipe_id)

func _on_tab_pressed(category_id: String):
	show_category(category_id)

func _on_recipe_pressed(recipe_id: String):
	if crafting_system == null:
		return

	crafting_system.craft(recipe_id)
	update_recipes()

func _on_crafted(item_id: String):
	message_label.text = "Создано: " + item_id
	update_recipes()

func _on_craft_failed(message: String):
	message_label.text = message
	update_recipes()
