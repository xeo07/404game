extends Node

signal crafted(item_id: String)
signal craft_failed(message: String)

@export var inventory_path: NodePath = NodePath("../Inventory")

@onready var inventory = get_node_or_null(inventory_path)

var categories := {
	"home": "Дом",
	"food": "Еда",
	"weapons": "Оружие",
	"defense": "Защита",
	"magic": "Магия",
	"resources": "Ресурсы"
}

var recipes := {
	# =========================
	# РУЧНОЙ КРАФТ БЕЗ ВЕРСТАКА
	# =========================

	"workbench": {
		"title": "Верстак",
		"result_id": "workbench",
		"result_title": "Верстак",
		"result_amount": 1,
		"station": "basic",
		"category": "basic",
		"ingredients": {
			"wood": 0,
			"stone": 0
		}
	},

	"campfire": {
		"title": "Костёр",
		"result_id": "campfire",
		"result_title": "Костёр",
		"result_amount": 1,
		"station": "basic",
		"category": "basic",
		"ingredients": {
			"wood": 0,
			"stone": 0
		}
	},

	"bed": {
		"title": "Кровать",
		"result_id": "bed",
		"result_title": "Кровать",
		"result_amount": 1,
		"station": "basic",
		"category": "basic",
		"ingredients": {
			"wood": 4,
			"grass": 3
		}
	},

	"club": {
		"title": "Дубина",
		"result_id": "club",
		"result_title": "Дубина",
		"result_amount": 1,
		"station": "basic",
		"category": "basic",
		"ingredients": {
		"wood": 2,
		"stick": 1
		}
	},

	# =========================
	# ВЕРСТАК — ДОМ
	# =========================

	"storage_chest": {
		"title": "Сундук игрока",
		"result_id": "storage_chest",
		"result_title": "Сундук игрока",
		"result_amount": 1,
		"station": "workbench",
		"category": "home",
		"ingredients": {
			"wood": 8,
			"iron": 1
		}
	},

	"wood_wall": {
		"title": "Деревянная стена",
		"result_id": "wood_wall",
		"result_title": "Деревянная стена",
		"result_amount": 1,
		"station": "workbench",
		"category": "home",
		"ingredients": {
			"wood": 2
		}
	},

	"stone_wall": {
		"title": "Каменная стена",
		"result_id": "stone_wall",
		"result_title": "Каменная стена",
		"result_amount": 1,
		"station": "workbench",
		"category": "home",
		"ingredients": {
			"stone": 3
		}
	},

	"iron_wall": {
		"title": "Железная стена",
		"result_id": "iron_wall",
		"result_title": "Железная стена",
		"result_amount": 1,
		"station": "workbench",
		"category": "home",
		"ingredients": {
			"iron": 3,
			"stone": 2
		}
	},

	"sandbag": {
		"title": "Мешок с песком",
		"result_id": "sandbag",
		"result_title": "Мешок с песком",
		"result_amount": 1,
		"station": "workbench",
		"category": "home",
		"ingredients": {
			"sand": 2,
			"grass": 1
		}
	},

	# =========================
	# ВЕРСТАК — РЕСУРСЫ
	# =========================

	"stick_bundle": {
		"title": "Палки",
		"result_id": "stick",
		"result_title": "Палка",
		"result_amount": 4,
		"station": "basic",
		"category": "basic",
		"ingredients": {
		"wood": 1
		}
	},

	# =========================
	# ВЕРСТАК — ЕДА
	# =========================

	"cooked_meat": {
		"title": "Жареное мясо",
		"result_id": "cooked_meat",
		"result_title": "Жареное мясо",
		"result_amount": 1,
		"station": "workbench",
		"category": "food",
		"ingredients": {
			"meat": 1,
			"coal": 1
		}
	},

	# =========================
	# ВЕРСТАК — ОРУЖИЕ
	# =========================

	"wooden_sword": {
		"title": "Деревянный меч",
		"result_id": "wooden_sword",
		"result_title": "Деревянный меч",
		"result_amount": 1,
		"station": "workbench",
		"category": "weapons",
		"ingredients": {
			"stick": 2,
			"wood": 2
		}
	},

	"stone_sword": {
		"title": "Каменный меч",
		"result_id": "stone_sword",
		"result_title": "Каменный меч",
		"result_amount": 1,
		"station": "workbench",
		"category": "weapons",
		"ingredients": {
			"stick": 2,
			"stone": 3
		}
	},

	"iron_sword": {
		"title": "Железный меч",
		"result_id": "iron_sword",
		"result_title": "Железный меч",
		"result_amount": 1,
		"station": "workbench",
		"category": "weapons",
		"ingredients": {
			"stick": 2,
			"iron": 4
		}
	},

	# =========================
	# ВЕРСТАК — ЗАЩИТА
	# =========================

	"leather_armor": {
		"title": "Кожаная броня",
		"result_id": "leather_armor",
		"result_title": "Кожаная броня",
		"result_amount": 1,
		"station": "workbench",
		"category": "defense",
		"ingredients": {
			"leather": 6
		}
	},

	"iron_armor": {
		"title": "Железная броня",
		"result_id": "iron_armor",
		"result_title": "Железная броня",
		"result_amount": 1,
		"station": "workbench",
		"category": "defense",
		"ingredients": {
			"iron": 8,
			"leather": 2
		}
	},

	"backpack": {
		"title": "Рюкзак",
		"result_id": "backpack",
		"result_title": "Рюкзак",
		"result_amount": 1,
		"station": "workbench",
		"category": "defense",
		"ingredients": {
			"leather": 4,
			"grass": 4
		}
	},

	# =========================
	# ВЕРСТАК — МАГИЯ
	# =========================

	"crystal_totem": {
		"title": "Кристальный тотем",
		"result_id": "crystal_totem",
		"result_title": "Кристальный тотем",
		"result_amount": 1,
		"station": "workbench",
		"category": "magic",
		"ingredients": {
			"crystal": 2,
			"gold": 2,
			"stone": 4
		}
	}
}

var item_titles := {
	"grass": "Трава",
	"stick": "Палка",
	"wood": "Дерево",
	"stone": "Камень",
	"sand": "Песок",
	"meat": "Мясо",
	"coal": "Уголь",
	"iron": "Железо",
	"gold": "Золото",
	"crystal": "Кристалл",
	"leather": "Кожа",

	"workbench": "Верстак",
	"campfire": "Костёр",
	"bed": "Кровать",
	"club": "Дубина",

	"storage_chest": "Сундук игрока",
	"wood_wall": "Деревянная стена",
	"stone_wall": "Каменная стена",
	"iron_wall": "Железная стена",
	"sandbag": "Мешок с песком",

	"wooden_sword": "Деревянный меч",
	"stone_sword": "Каменный меч",
	"iron_sword": "Железный меч",

	"leather_armor": "Кожаная броня",
	"iron_armor": "Железная броня",
	"backpack": "Рюкзак",

	"cooked_meat": "Жареное мясо",
	"crystal_totem": "Кристальный тотем"
}

func get_recipes_for_station(station: String) -> Array:
	var result := []

	for recipe_id in recipes.keys():
		var recipe = recipes[recipe_id]

		if recipe["station"] == station:
			result.append(recipe_id)

	return result

func get_recipes_for_category(category: String) -> Array:
	var result := []

	for recipe_id in recipes.keys():
		var recipe = recipes[recipe_id]

		if recipe["station"] == "workbench" and recipe["category"] == category:
			result.append(recipe_id)

	return result

func can_craft(recipe_id: String) -> bool:
	if inventory == null:
		return false

	if not recipes.has(recipe_id):
		return false

	var recipe = recipes[recipe_id]

	for item_id in recipe["ingredients"].keys():
		var needed_amount = int(recipe["ingredients"][item_id])

		if inventory.get_total_item_count(item_id) < needed_amount:
			return false

	if not inventory.can_add_item(recipe["result_id"], recipe["result_amount"]):
		return false

	return true

func craft(recipe_id: String) -> bool:
	if inventory == null:
		push_error("CraftingSystem не нашёл Inventory.")
		return false

	if not recipes.has(recipe_id):
		craft_failed.emit("Нет такого рецепта")
		return false

	if not can_craft(recipe_id):
		craft_failed.emit("Не хватает ресурсов")
		return false

	var recipe = recipes[recipe_id]

	for item_id in recipe["ingredients"].keys():
		var needed_amount = int(recipe["ingredients"][item_id])
		inventory.remove_item(item_id, needed_amount)

	inventory.add_item(
		recipe["result_id"],
		recipe["result_title"],
		recipe["result_amount"]
	)

	crafted.emit(recipe["result_id"])
	return true

func get_recipe_text(recipe_id: String) -> String:
	if not recipes.has(recipe_id):
		return ""

	var recipe = recipes[recipe_id]
	var text = recipe["title"] + "\n"

	var ingredient_texts := []

	for item_id in recipe["ingredients"].keys():
		var item_title = item_titles.get(item_id, item_id)
		var needed_amount = int(recipe["ingredients"][item_id])
		var current_amount = 0

		if inventory != null:
			current_amount = inventory.get_total_item_count(item_id)

		ingredient_texts.append(item_title + ": " + str(current_amount) + "/" + str(needed_amount))

	text += "Нужно: " + ", ".join(ingredient_texts)

	return text
