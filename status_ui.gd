extends Control

@export var player_stats_path: NodePath = NodePath("../../PlayerStats")
@export var player_path: NodePath = NodePath("../../Player")

var player_stats
var player

var health_bar: ProgressBar
var hunger_bar: ProgressBar
var health_label: Label
var hunger_label: Label
var armor_label: Label

var death_panel: Panel
var ghost_respawn_button: Button

func _ready():
	call_deferred("_finish_ready")

func _finish_ready():
	player_stats = get_node_or_null(player_stats_path)
	player = get_node_or_null(player_path)

	if player_stats == null:
		push_error("StatusUI не нашёл PlayerStats.")
		return

	if player == null:
		push_error("StatusUI не нашёл Player.")
		return

	create_ui()

	player_stats.changed.connect(update_from_stats)
	player_stats.died.connect(show_death_menu)

	get_viewport().size_changed.connect(update_ui_positions)

	update_from_stats()
	update_ui_positions()

func create_ui():
	position = Vector2(20, 20)
	size = Vector2(260, 80)

	health_label = Label.new()
	health_label.text = "Здоровье"
	health_label.position = Vector2(0, 0)
	health_label.size = Vector2(100, 20)
	add_child(health_label)

	health_bar = ProgressBar.new()
	health_bar.position = Vector2(100, 0)
	health_bar.size = Vector2(160, 20)
	health_bar.min_value = 0
	health_bar.max_value = 100
	health_bar.show_percentage = false
	add_child(health_bar)

	hunger_label = Label.new()
	hunger_label.text = "Голод"
	hunger_label.position = Vector2(0, 35)
	hunger_label.size = Vector2(100, 20)
	add_child(hunger_label)

	hunger_bar = ProgressBar.new()
	hunger_bar.position = Vector2(100, 35)
	hunger_bar.size = Vector2(160, 20)
	hunger_bar.min_value = 0
	hunger_bar.max_value = 100
	hunger_bar.show_percentage = false
	add_child(hunger_bar)
	
	armor_label = Label.new()
	armor_label.text = "Броня: нет"
	armor_label.position = Vector2(0, 65)
	armor_label.size = Vector2(260, 20)
	add_child(armor_label)

	create_death_panel()
	create_ghost_respawn_button()

func create_death_panel():
	death_panel = Panel.new()
	death_panel.size = Vector2(360, 190)
	death_panel.visible = false
	add_child(death_panel)

	var title = Label.new()
	title.text = "ТЫ УМЕР"
	title.position = Vector2(0, 20)
	title.size = Vector2(360, 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	death_panel.add_child(title)

	var info = Label.new()
	info.text = "Выбери, что делать дальше"
	info.position = Vector2(0, 65)
	info.size = Vector2(360, 25)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_panel.add_child(info)

	var respawn_button = Button.new()
	respawn_button.text = "Возродиться"
	respawn_button.position = Vector2(35, 115)
	respawn_button.size = Vector2(130, 42)
	respawn_button.pressed.connect(_on_respawn_pressed)
	death_panel.add_child(respawn_button)

	var ghost_button = Button.new()
	ghost_button.text = "Стать призраком"
	ghost_button.position = Vector2(190, 115)
	ghost_button.size = Vector2(140, 42)
	ghost_button.pressed.connect(_on_ghost_pressed)
	death_panel.add_child(ghost_button)

func create_ghost_respawn_button():
	ghost_respawn_button = Button.new()
	ghost_respawn_button.text = "Возродиться"
	ghost_respawn_button.size = Vector2(150, 40)
	ghost_respawn_button.visible = false
	ghost_respawn_button.pressed.connect(_on_respawn_pressed)
	add_child(ghost_respawn_button)

func update_from_stats():
	if player_stats == null:
		return

	if health_bar == null or hunger_bar == null:
		return

	health_bar.max_value = player_stats.max_health
	health_bar.value = player_stats.health

	hunger_bar.max_value = player_stats.max_hunger
	hunger_bar.value = player_stats.hunger

	health_label.text = "Здоровье: " + str(round(player_stats.health))
	hunger_label.text = "Голод: " + str(round(player_stats.hunger))
	
	if armor_label != null:
		if player_stats.armor_name == "":
			armor_label.text = "Броня: нет"
		else:
			armor_label.text = "Броня: " + player_stats.armor_name
		
func show_death_menu():
	var crafting_ui = get_node_or_null("../CraftingUI")

	if crafting_ui != null:
		if crafting_ui.has_method("close"):
			crafting_ui.close()
		else:
			crafting_ui.visible = false

	var chest_ui = get_node_or_null("../ChestUI")

	if chest_ui != null:
		if chest_ui.has_method("close"):
			chest_ui.close()
		else:
			chest_ui.visible = false

	death_panel.visible = true
	ghost_respawn_button.visible = false

	death_panel.z_index = 100

	update_ui_positions()

func update_ui_positions():
	var screen_size = get_viewport().get_visible_rect().size

	if death_panel != null:
		death_panel.position = Vector2(
			(screen_size.x - death_panel.size.x) / 2,
			(screen_size.y - death_panel.size.y) / 2
		) - position

	if ghost_respawn_button != null:
		ghost_respawn_button.position = Vector2(
			screen_size.x - ghost_respawn_button.size.x - 20,
			20
		) - position

func _on_respawn_pressed():
	if player != null:
		player.respawn_player()

	if death_panel != null:
		death_panel.visible = false

	if ghost_respawn_button != null:
		ghost_respawn_button.visible = false

func _on_ghost_pressed():
	if player != null:
		player.enter_ghost_mode()

	if death_panel != null:
		death_panel.visible = false

	if ghost_respawn_button != null:
		ghost_respawn_button.visible = true
