extends Control

@export var inventory_path: NodePath = NodePath("../../Inventory")
@export var player_path: NodePath = NodePath("../../Player")

var inventory
var player
var current_chest = null

var panel: Panel
var title_label: Label
var message_label: Label
var slot_buttons: Array = []

var selected_chest_slot_index: int = 0

func _ready():
	visible = false
	call_deferred("_finish_ready")

func _finish_ready():
	inventory = get_node_or_null(inventory_path)
	player = get_node_or_null(player_path)

	create_ui()
	update_position()

	get_viewport().size_changed.connect(update_position)

func create_ui():
	panel = Panel.new()
	panel.size = Vector2(440, 360)
	add_child(panel)

	title_label = Label.new()
	title_label.text = "СУНДУК"
	title_label.position = Vector2(0, 15)
	title_label.size = Vector2(440, 35)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 24)
	panel.add_child(title_label)

	var close_button = Button.new()
	close_button.text = "Закрыть"
	close_button.position = Vector2(320, 18)
	close_button.size = Vector2(90, 30)
	close_button.pressed.connect(close)
	panel.add_child(close_button)

	var grid = GridContainer.new()
	grid.columns = 4
	grid.position = Vector2(35, 70)
	grid.size = Vector2(370, 140)
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	panel.add_child(grid)

	slot_buttons.clear()

	for i in range(8):
		var button = Button.new()
		button.custom_minimum_size = Vector2(86, 58)
		button.pressed.connect(select_chest_slot.bind(i))
		grid.add_child(button)
		slot_buttons.append(button)

	var deposit_button = Button.new()
	deposit_button.text = "Положить выбранный слот"
	deposit_button.position = Vector2(35, 230)
	deposit_button.size = Vector2(180, 42)
	deposit_button.pressed.connect(deposit_selected_inventory_slot)
	panel.add_child(deposit_button)

	var withdraw_button = Button.new()
	withdraw_button.text = "Забрать выбранный слот"
	withdraw_button.position = Vector2(225, 230)
	withdraw_button.size = Vector2(180, 42)
	withdraw_button.pressed.connect(withdraw_selected_chest_slot)
	panel.add_child(withdraw_button)

	message_label = Label.new()
	message_label.text = ""
	message_label.position = Vector2(0, 295)
	message_label.size = Vector2(440, 35)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(message_label)

func update_position():
	var screen_size = get_viewport().get_visible_rect().size

	position = Vector2(
		(screen_size.x - 440) / 2,
		(screen_size.y - 360) / 2
	)

func open_chest(chest):
	current_chest = chest
	selected_chest_slot_index = 0
	visible = true
	message_label.text = ""
	update_chest_ui()

func close():
	visible = false
	current_chest = null

func select_chest_slot(index: int):
	selected_chest_slot_index = index
	update_chest_ui()

func update_chest_ui():
	if current_chest == null:
		return

	for i in range(slot_buttons.size()):
		var button = slot_buttons[i]
		var slot = current_chest.get_chest_slot(i)

		var prefix = ""

		if i == selected_chest_slot_index:
			prefix = "> "
		else:
			prefix = ""

		if slot == null:
			button.text = prefix + str(i + 1) + "\nПусто"
		else:
			button.text = prefix + str(i + 1) + "\n" + slot["title"] + " x" + str(slot["amount"])

func deposit_selected_inventory_slot():
	if current_chest == null:
		return

	if inventory == null:
		return

	if player == null:
		return

	var selected_inventory_slot = int(player.get("selected_slot_index"))
	var slot = inventory.get_slot(selected_inventory_slot)

	if slot == null:
		message_label.text = "В выбранном слоте пусто"
		return

	var amount = int(slot["amount"])

	var added = current_chest.add_item_to_chest(
		slot["id"],
		slot["title"],
		amount
	)

	if not added:
		message_label.text = "В сундуке нет места"
		return

	inventory.remove_from_slot(selected_inventory_slot, amount)

	message_label.text = "Положено: " + slot["title"] + " x" + str(amount)

	update_chest_ui()

func withdraw_selected_chest_slot():
	if current_chest == null:
		return

	if inventory == null:
		return

	var slot = current_chest.get_chest_slot(selected_chest_slot_index)

	if slot == null:
		message_label.text = "В слоте сундука пусто"
		return

	var amount = int(slot["amount"])

	if not inventory.can_add_item(slot["id"], amount):
		message_label.text = "В инвентаре нет места"
		return

	inventory.add_item(
		slot["id"],
		slot["title"],
		amount
	)

	current_chest.remove_from_chest_slot(selected_chest_slot_index, amount)

	message_label.text = "Забрано: " + slot["title"] + " x" + str(amount)

	update_chest_ui()
