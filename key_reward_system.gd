extends Node

@export var inventory_path: NodePath = NodePath("../Inventory")
@export var day_night_system_path: NodePath = NodePath("../DayNightSystem")

@export var key_interval_days: int = 5
@export var keys_per_reward: int = 1

@onready var inventory = get_node_or_null(inventory_path)
@onready var day_night_system = get_node_or_null(day_night_system_path)

func _ready():
	call_deferred("_finish_ready")

func _finish_ready():
	if inventory == null:
		push_error("KeyRewardSystem не нашёл Inventory.")
		return

	if day_night_system == null:
		push_error("KeyRewardSystem не нашёл DayNightSystem.")
		return

	day_night_system.new_day.connect(_on_new_day)

func _on_new_day(day_number: int):
	if day_number % key_interval_days != 0:
		return

	give_key()

func give_key():
	if inventory == null:
		return

	if not inventory.can_add_item("key", keys_per_reward):
		print("Нет места для ключа.")
		return

	inventory.add_item("key", "Ключ", keys_per_reward)
	print("Получен ключ!")
