extends CharacterBody2D

@export var day_speed: float = 70.0
@export var night_speed: float = 115.0

@export var day_detection_distance: float = 150.0
@export var night_detection_distance: float = 360.0

@export var attack_distance: float = 38.0
@export var day_damage: float = 6.0
@export var night_damage: float = 10.0
@export var attack_cooldown: float = 1.0

@export var max_health: float = 50.0

var health: float
var player
var player_stats
var day_night_system
var attack_timer: float = 0.0
var last_move_direction := Vector2.DOWN

@onready var enemy_sprite = get_node_or_null("EnemySprite")
@onready var health_label = get_node_or_null("HealthLabel")

func _ready():
	add_to_group("enemy")

	health = max_health

	var main = get_tree().current_scene

	if main != null:
		player = main.get_node_or_null("Player")
		player_stats = main.get_node_or_null("PlayerStats")
		day_night_system = main.get_node_or_null("DayNightSystem")

	update_health_label()
	update_animation(false, Vector2.DOWN)

func _physics_process(delta):
	if player == null:
		return

	if player_stats == null:
		return

	if player_stats.is_dead:
		velocity = Vector2.ZERO
		move_and_slide()
		update_animation(false, last_move_direction)
		return

	if player.get("is_ghost") == true:
		velocity = Vector2.ZERO
		move_and_slide()
		update_animation(false, last_move_direction)
		return

	if attack_timer > 0:
		attack_timer -= delta

	var distance_to_player = global_position.distance_to(player.global_position)
	var current_detection_distance = get_current_detection_distance()

	if distance_to_player > current_detection_distance:
		velocity = Vector2.ZERO
		move_and_slide()
		update_animation(false, last_move_direction)
		return

	var direction = global_position.direction_to(player.global_position)

	if distance_to_player > attack_distance:
		velocity = direction * get_current_speed()
		last_move_direction = get_cardinal_direction(direction)
		update_animation(true, last_move_direction)
	else:
		velocity = Vector2.ZERO
		try_attack()
		update_animation(false, last_move_direction)

	move_and_slide()

func get_cardinal_direction(direction: Vector2) -> Vector2:
	if abs(direction.x) > abs(direction.y):
		return Vector2(sign(direction.x), 0)

	return Vector2(0, sign(direction.y))

func update_animation(is_moving: bool, direction: Vector2):
	if enemy_sprite == null:
		return

	if direction.x != 0:
		enemy_sprite.flip_h = direction.x < 0

		if is_moving:
			play_animation_if_needed("walk_side")
		else:
			play_animation_if_needed("idle_side")

		return

	enemy_sprite.flip_h = false

	if direction.y < 0:
		if is_moving:
			play_animation_if_needed("walk_up")
		else:
			play_animation_if_needed("idle_up")
	else:
		if is_moving:
			play_animation_if_needed("walk_down")
		else:
			play_animation_if_needed("idle_down")

func play_animation_if_needed(animation_name: String):
	if enemy_sprite == null:
		return

	if enemy_sprite.animation != animation_name:
		enemy_sprite.play(animation_name)
		return

	if not enemy_sprite.is_playing():
		enemy_sprite.play(animation_name)

func is_night_now() -> bool:
	if day_night_system == null:
		return false

	return day_night_system.is_night

func get_current_speed() -> float:
	if is_night_now():
		return night_speed

	return day_speed

func get_current_detection_distance() -> float:
	if is_night_now():
		return night_detection_distance

	return day_detection_distance

func get_current_damage() -> float:
	if is_night_now():
		return night_damage

	return day_damage

func try_attack():
	if attack_timer > 0:
		return

	attack_timer = attack_cooldown

	if player_stats != null:
		player_stats.take_damage(get_current_damage())

func take_damage(amount: float):
	health -= amount

	if health < 0:
		health = 0

	update_health_label()
	flash_hit()

	if health <= 0:
		die()

func update_health_label():
	if health_label == null:
		return

	health_label.text = str(round(health))

func flash_hit():
	if enemy_sprite == null:
		return

	enemy_sprite.modulate = Color(1.0, 0.45, 0.45)

	await get_tree().create_timer(0.12).timeout

	if enemy_sprite != null:
		enemy_sprite.modulate = Color(1, 1, 1, 1)

func die():
	drop_loot()
	queue_free()

func drop_loot():
	var main = get_tree().current_scene

	if main == null:
		return

	var drop_system = main.get_node_or_null("DropSystem")

	if drop_system == null:
		push_error("Enemy не нашёл DropSystem.")
		return

	var rng = RandomNumberGenerator.new()
	rng.randomize()

	# Мясо падает всегда
	drop_system.create_dropped_item_at_position(
		"meat",
		"Мясо",
		1,
		global_position + Vector2(-12, 0)
	)

	# Кожа падает с шансом 50%
	if rng.randf() <= 0.5:
		drop_system.create_dropped_item_at_position(
			"leather",
			"Кожа",
			1,
			global_position + Vector2(12, 0)
		)
