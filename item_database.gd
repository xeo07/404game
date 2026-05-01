extends Node

var items := {
	"grass": {
		"title": "Трава",
		"short": "ТРВ",
		"color": Color(0.2, 0.8, 0.2),
		"icon_path": "res://assets/icons/grass.png",
		"world_icon_path": "res://assets/world/grass_world.png"
	},
	"wood": {
		"title": "Дерево",
		"short": "ДЕР",
		"color": Color(0.55, 0.3, 0.1),
		"icon_path": "res://assets/icons/wood.png",
		"world_icon_path": "res://assets/world/tree_world.png"
	},
	"stone": {
		"title": "Камень",
		"short": "КАМ",
		"color": Color(0.55, 0.55, 0.55),
		"icon_path": "res://assets/icons/stone.png",
		"world_icon_path": "res://assets/world/stone_world.png"
	},
	"apple": {
		"title": "Яблоко",
		"short": "ЯБЛ",
		"color": Color(0.9, 0.05, 0.05),
		"icon_path": "res://assets/icons/apple.png",
		"world_icon_path": "res://assets/world/apple_world.png"
	},
	"meat": {
		"title": "Мясо",
		"short": "МЯС",
		"color": Color(0.7, 0.2, 0.2),
		"icon_path": "res://assets/icons/meat.png"
	},
	"iron": {
		"title": "Железо",
		"short": "ЖЕЛ",
		"color": Color(0.75, 0.75, 0.8),
		"icon_path": "res://assets/icons/iron.png"
	},
	"sand": {
		"title": "Песок",
		"short": "ПЕС",
		"color": Color(0.85, 0.75, 0.45),
		"icon_path": "res://assets/icons/sand.png"
	},
	"gold": {
		"title": "Золото",
		"short": "ЗЛТ",
		"color": Color(1.0, 0.75, 0.1),
		"icon_path": "res://assets/icons/gold.png"
	},
	"crystal": {
		"title": "Кристалл",
		"short": "КРС",
		"color": Color(0.0, 0.9, 0.8),
		"icon_path": "res://assets/icons/crystal.png"
	},
	"key": {
		"title": "Ключ",
		"short": "КЛЮ",
		"color": Color(1.0, 0.95, 0.25),
		"icon_path": "res://assets/icons/key.png"
	},
	"wood_wall": {
		"title": "Деревянная стена",
		"short": "Д.С",
		"color": Color(0.45, 0.23, 0.08),
		"icon_path": "res://assets/icons/wood_wall.png"
	},
	"stone_wall": {
		"title": "Каменная стена",
		"short": "К.С",
		"color": Color(0.45, 0.45, 0.45),
		"icon_path": "res://assets/icons/stone_wall.png"
	},
	"sandbag": {
		"title": "Мешок с песком",
		"short": "М.П",
		"color": Color(0.75, 0.62, 0.35),
		"icon_path": "res://assets/icons/sandbag.png"
	},
	"club": {
		"title": "Дубина",
		"short": "ДУБ",
		"color": Color(0.45, 0.24, 0.08),
		"icon_path": "res://assets/icons/club.png",
		"world_icon_path": ""
	},
	"leather": {
		"title": "Кожа",
		"short": "КОЖ",
		"color": Color(0.5, 0.28, 0.12),
		"icon_path": "res://assets/icons/leather.png",
		"world_icon_path": ""
	},
	"bed": {
		"title": "Кровать",
		"short": "КРВ",
		"color": Color(0.45, 0.65, 1.0),
		"icon_path": "",
		"world_icon_path": "res://assets/world/bed_world.png"
	},
	"cooked_meat": {
		"title": "Жареное мясо",
		"short": "Ж.М",
		"color": Color(0.85, 0.38, 0.12),
		"icon_path": "res://assets/icons/cooked_meat.png",
		"world_icon_path": ""
	},
	"storage_chest": {
		"title": "Сундук игрока",
		"short": "СУН",
		"color": Color(0.45, 0.23, 0.08),
		"icon_path": "res://assets/icons/storage_chest.png",
		"world_icon_path": "res://assets/world/storage_chest_world.png"
	}
}

func has_item(item_id: String) -> bool:
	return items.has(item_id)

func get_title(item_id: String) -> String:
	if not items.has(item_id):
		return item_id

	return items[item_id]["title"]

func get_short_name(item_id: String) -> String:
	if not items.has(item_id):
		return "???"

	return items[item_id]["short"]

func get_color(item_id: String) -> Color:
	if not items.has(item_id):
		return Color(1, 1, 1)

	return items[item_id]["color"]

func get_icon(item_id: String):
	if not items.has(item_id):
		return null

	var icon_path = items[item_id]["icon_path"]

	if ResourceLoader.exists(icon_path):
		return load(icon_path)

	return null

func get_world_icon(item_id: String):
	if not items.has(item_id):
		return null

	if not items[item_id].has("world_icon_path"):
		return null

	var icon_path = items[item_id]["world_icon_path"]

	if icon_path == "":
		return null

	if not FileAccess.file_exists(icon_path):
		return null

	return load(icon_path)
