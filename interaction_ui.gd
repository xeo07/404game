extends Control

@export var player_path: NodePath = NodePath("../../Player")
@export var harvest_hint_distance: float = 72.0

@export var panel_width: float = 260.0
@export var panel_height: float = 28.0
@export var margin_right: float = 20.0
@export var margin_bottom: float = 25.0

var player

var panel: Panel
var hint_label: Label

func _ready():
	visible = true
	call_deferred("_finish_ready")

func _finish_ready():
	player = get_node_or_null(player_path)
	create_ui()
	update_position()
	get_viewport().size_changed.connect(update_position)

func _process(_delta):
	update_hint()

func create_ui():
	panel = Panel.new()
	panel.size = Vector2(panel_width, panel_height)

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.05, 0.75)
	style.border_color = Color(1, 1, 1, 0.8)
	style.set_border_width_all(2)
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	panel.add_theme_stylebox_override("panel", style)

	add_child(panel)

	hint_label = Label.new()
	hint_label.position = Vector2(0, 0)
	hint_label.size = panel.size
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 13)
	panel.add_child(hint_label)

	panel.visible = false

func update_position():
	if panel == null:
		return

	var screen_size = get_viewport().get_visible_rect().size

	panel.position = Vector2(
		screen_size.x - panel_width - margin_right,
		screen_size.y - panel_height - margin_bottom
	)

func update_hint():
	if player == null or panel == null or hint_label == null:
		return

	var text := ""

	text = get_interactable_hint()

	if text == "":
		text = get_collectable_hint()

	if text == "":
		text = get_enemy_hint()
		
	if text == "":
		text = get_animal_hint()
		
	if text == "":
		text = get_harvestable_hint()

	if text == "":
		text = get_breakable_block_hint()

	panel.visible = text != ""
	hint_label.text = text

func get_interactable_hint() -> String:
	var nearest_object = null
	var nearest_distance = 999999.0

	for object in get_tree().get_nodes_in_group("interactable"):
		if object == null:
			continue

		var interact_distance = object.get("interact_distance")
		if interact_distance == null:
			continue

		var distance = player.global_position.distance_to(object.global_position)

		if distance > float(interact_distance):
			continue

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_object = object

	if nearest_object == null:
		return ""

	if nearest_object.has_method("get_interaction_text"):
		return nearest_object.get_interaction_text()

	return "E - взаимодействовать"

func get_collectable_hint() -> String:
	var nearest_resource = null
	var nearest_distance = 999999.0

	for resource in get_tree().get_nodes_in_group("resource"):
		if resource == null:
			continue

		if resource.has_method("can_be_collected"):
			if not resource.can_be_collected():
				continue

		var collect_distance = resource.get("collect_distance")
		if collect_distance == null:
			collect_distance = 70.0

		var distance = player.global_position.distance_to(resource.global_position)

		if distance > float(collect_distance):
			continue

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_resource = resource

	if nearest_resource == null:
		return ""

	var title = str(nearest_resource.get("resource_title"))
	return "E - подобрать " + title

func get_harvestable_hint() -> String:
	var nearest_resource = null
	var nearest_distance = 999999.0

	for resource in get_tree().get_nodes_in_group("harvestable"):
		if resource == null:
			continue

		var distance = player.global_position.distance_to(resource.global_position)

		if distance > harvest_hint_distance:
			continue

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_resource = resource

	if nearest_resource == null:
		return ""

	var title = str(nearest_resource.get("resource_title"))
	return "Space - добыть " + title

func get_enemy_hint() -> String:
	var nearest_enemy = null
	var nearest_distance = 999999.0

	for enemy in get_tree().get_nodes_in_group("enemy"):
		if enemy == null:
			continue

		var distance = player.global_position.distance_to(enemy.global_position)

		if distance > harvest_hint_distance:
			continue

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy

	if nearest_enemy == null:
		return ""

	return "Space - атаковать врага"

func get_breakable_block_hint() -> String:
	var nearest_block = null
	var nearest_distance = 999999.0

	for block in get_tree().get_nodes_in_group("breakable_block"):
		if block == null:
			continue

		var distance = player.global_position.distance_to(block.global_position)

		if distance > harvest_hint_distance:
			continue

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_block = block

	if nearest_block == null:
		return ""

	var title = "блок"

	if nearest_block.get("item_title") != null:
		title = str(nearest_block.get("item_title"))

	return "Space - сломать " + title

func get_animal_hint() -> String:
	var nearest_animal = null
	var nearest_distance = 999999.0

	for animal in get_tree().get_nodes_in_group("animal"):
		if animal == null:
			continue

		var distance = player.global_position.distance_to(animal.global_position)

		if distance > harvest_hint_distance:
			continue

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_animal = animal

	if nearest_animal == null:
		return ""

	var title = "животное"

	if nearest_animal.get("animal_title") != null:
		title = str(nearest_animal.get("animal_title"))

	return "Space - атаковать " + title
