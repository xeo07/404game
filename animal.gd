extends CharacterBody2D

@export var animal_id: String = "rabbit"
@export var animal_title: String = "Кролик"

@export var max_health: float = 25.0
@export var speed: float = 80.0
@export var flee_distance: float = 160.0
@export var wander_speed: float = 35.0

@export var meat_drop: int = 1
@export var leather_drop_chance: float = 0.2

@export var visual_color: Color = Color(0.8, 0.8, 0.8)
@export var texture_path: String = ""

var health: float
var player
var rng := RandomNumberGenerator.new()

var wander_direction := Vector2.ZERO
var wander_timer: float = 0.0

var visual_node: Node2D
var health_label: Label

func _ready():
	add_to_group("animal")

	rng.randomize()
	health = max_health

	var main = get_tree().current_scene
	if main != null:
		player = main.get_node_or_null("Player")

	create_visual()
	create_collision()
	update_health_label()

func _physics_process(delta):
	if player == null:
		wander(delta)
		return

	var distance_to_player = global_position.distance_to(player.global_position)

	if distance_to_player <= flee_distance:
		flee_from_player()
	else:
		wander(delta)

	move_and_slide()

func flee_from_player():
	var direction = player.global_position.direction_to(global_position)
	velocity = direction * speed

func wander(delta):
	wander_timer -= delta

	if wander_timer <= 0:
		wander_timer = rng.randf_range(1.0, 2.5)

		var angle = rng.randf_range(0.0, TAU)
		wander_direction = Vector2(cos(angle), sin(angle))

		if rng.randf() < 0.25:
			wander_direction = Vector2.ZERO

	velocity = wander_direction * wander_speed

func take_damage(amount: float):
	health -= amount

	if health < 0:
		health = 0

	update_health_label()
	flash_hit()

	if health <= 0:
		die()

func die():
	drop_loot()
	queue_free()

func drop_loot():
	var main = get_tree().current_scene

	if main == null:
		return

	var drop_system = main.get_node_or_null("DropSystem")

	if drop_system == null:
		return

	if meat_drop > 0:
		drop_system.create_dropped_item_at_position(
			"meat",
			"Мясо",
			meat_drop,
			global_position + Vector2(-10, 0)
		)

	if rng.randf() <= leather_drop_chance:
		drop_system.create_dropped_item_at_position(
			"leather",
			"Кожа",
			1,
			global_position + Vector2(10, 0)
		)

func create_visual():
	if texture_path != "" and FileAccess.file_exists(texture_path):
		var animal_texture = load(texture_path)

		var sprite = Sprite2D.new()
		sprite.texture = animal_texture
		sprite.z_index = 3

		var texture_size = animal_texture.get_size()

		if texture_size.x > 0 and texture_size.y > 0:
			var target_size = 42.0

			if animal_id == "boar":
				target_size = 56.0

			var scale_x = target_size / texture_size.x
			var scale_y = target_size / texture_size.y
			var final_scale = min(scale_x, scale_y)

			sprite.scale = Vector2(final_scale, final_scale)

		add_child(sprite)
		visual_node = sprite
	else:
		var body = Polygon2D.new()
		body.polygon = PackedVector2Array([
			Vector2(-14, -10),
			Vector2(14, -10),
			Vector2(14, 10),
			Vector2(-14, 10)
		])
		body.color = visual_color
		body.z_index = 3
		add_child(body)
		visual_node = body

	health_label = Label.new()
	health_label.position = Vector2(-20, -34)
	health_label.size = Vector2(40, 20)
	health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	health_label.add_theme_font_size_override("font_size", 11)
	health_label.z_index = 5
	add_child(health_label)

func create_collision():
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()

	if animal_id == "boar":
		shape.size = Vector2(28, 22)
	else:
		shape.size = Vector2(20, 18)

	collision.shape = shape
	add_child(collision)

func update_health_label():
	if health_label == null:
		return

	health_label.text = str(round(health))

func flash_hit():
	if visual_node == null:
		return

	visual_node.modulate = Color(1.4, 0.5, 0.5, 1.0)

	await get_tree().create_timer(0.1).timeout

	if visual_node != null:
		visual_node.modulate = Color(1, 1, 1, 1)
