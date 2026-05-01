extends Node2D

@export var resource_id: String = "wood"
@export var resource_title: String = "Дерево"
@export var amount: int = 1
@export var collect_distance: float = 70.0
@export var visual_color: Color = Color(1, 1, 1)

var icon_texture = null

func _ready():
	add_to_group("resource")
	create_visual()

func create_visual():
	var shadow = Polygon2D.new()
	shadow.polygon = PackedVector2Array([
		Vector2(-12, 8),
		Vector2(12, 8),
		Vector2(10, 14),
		Vector2(-10, 14)
	])
	shadow.color = Color(0, 0, 0, 0.25)
	shadow.z_index = 1
	add_child(shadow)

	if icon_texture != null:
		var sprite = Sprite2D.new()
		sprite.texture = icon_texture
		sprite.z_index = 2

		var texture_size = icon_texture.get_size()

		if texture_size.x > 0 and texture_size.y > 0:
			var scale_x = 28.0 / texture_size.x
			var scale_y = 28.0 / texture_size.y
			var final_scale = min(scale_x, scale_y)
			sprite.scale = Vector2(final_scale, final_scale)

		add_child(sprite)
	else:
		var item_visual = Polygon2D.new()
		item_visual.polygon = PackedVector2Array([
			Vector2(-10, -10),
			Vector2(10, -10),
			Vector2(10, 10),
			Vector2(-10, 10)
		])
		item_visual.color = visual_color
		item_visual.z_index = 2
		add_child(item_visual)

	var count_label = Label.new()
	count_label.text = str(amount)
	count_label.position = Vector2(-6, -26)
	count_label.size = Vector2(30, 20)
	count_label.z_index = 3
	count_label.add_theme_font_size_override("font_size", 12)
	add_child(count_label)

func collect() -> Dictionary:
	queue_free()

	return {
		"id": resource_id,
		"title": resource_title,
		"amount": amount
	}
