extends Node

@export var inventory_path: NodePath = NodePath("../Inventory")
@export var player_stats_path: NodePath = NodePath("../PlayerStats")

@onready var inventory = get_node_or_null(inventory_path)
@onready var player_stats = get_node_or_null(player_stats_path)

var food_values := {
	"apple": 25.0,
	"meat": 45.0,
	"cooked_meat": 70.0
}

var armor_values := {
	"leather_armor": {
		"title": "Кожаная броня",
		"reduction": 0.25
	},
	"iron_armor": {
		"title": "Железная броня",
		"reduction": 0.45
	}
}

func use_selected_slot(slot_index: int) -> bool:
	if inventory == null:
		push_error("ItemUseSystem не нашёл Inventory.")
		return false

	if player_stats == null:
		push_error("ItemUseSystem не нашёл PlayerStats.")
		return false

	var slot = inventory.get_slot(slot_index)

	if slot == null:
		return false

	var item_id = slot["id"]

	if food_values.has(item_id):
		var hunger_restore = food_values[item_id]
		player_stats.restore_hunger(hunger_restore)
		inventory.remove_from_slot(slot_index, 1)
		return true

	if item_id == "backpack":
		inventory.add_slots(4)
		inventory.remove_from_slot(slot_index, 1)
		print("Рюкзак использован: +4 слота")
		return true

	if armor_values.has(item_id):
		var armor_data = armor_values[item_id]

		player_stats.equip_armor(
			armor_data["title"],
			float(armor_data["reduction"])
		)

		inventory.remove_from_slot(slot_index, 1)
		print("Надета броня: ", armor_data["title"])
		return true

	print("Этот предмет пока нельзя использовать: ", slot["title"])
	return false
