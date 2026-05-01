extends Control

@export var day_night_system_path: NodePath = NodePath("../../DayNightSystem")
@export var world_light_path: NodePath = NodePath("../../WorldLight")

var day_night_system
var world_light

var time_label: Label

func _ready():
	call_deferred("_finish_ready")

func _finish_ready():
	day_night_system = get_node_or_null(day_night_system_path)
	world_light = get_node_or_null(world_light_path)

	if day_night_system == null:
		push_error("DayNightUI не нашёл DayNightSystem.")
		return

	if world_light == null:
		push_error("DayNightUI не нашёл WorldLight.")
		return

	create_ui()

	day_night_system.changed.connect(update_from_time)
	get_viewport().size_changed.connect(update_position)

	update_from_time()
	update_position()

func create_ui():
	time_label = Label.new()
	time_label.size = Vector2(260, 30)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.add_theme_font_size_override("font_size", 18)
	add_child(time_label)

func update_position():
	var screen_size = get_viewport().get_visible_rect().size

	position = Vector2(
		(screen_size.x - 260) / 2,
		20
	)

func update_from_time():
	if day_night_system == null:
		return

	if time_label == null:
		return

	var text = day_night_system.get_day_text() + " | " + day_night_system.get_time_text()

	if day_night_system.is_night:
		text += " | Ночь"
	else:
		text += " | День"

	time_label.text = text

	if world_light != null:
		world_light.color = day_night_system.get_light_color()
