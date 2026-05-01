extends CharacterBody2D

@export var speed: float = 220.0
@export var ghost_speed: float = 260.0
@export var sprite_scale: float = 0.05

var selected_slot_index: int = 0
var last_move_direction := Vector2.DOWN

var controls_locked: bool = false
var is_ghost: bool = false

@onready var inventory = get_parent().get_node_or_null("Inventory")
@onready var hotbar_ui = get_parent().get_node_or_null("CanvasLayer/HotbarUI")
@onready var crafting_ui = get_parent().get_node_or_null("CanvasLayer/CraftingUI")
@onready var crafting_system = get_parent().get_node_or_null("CraftingSystem")
@onready var building_system = get_parent().get_node_or_null("BuildingSystem")
@onready var player_stats = get_parent().get_node_or_null("PlayerStats")
@onready var item_use_system = get_parent().get_node_or_null("ItemUseSystem")
@onready var drop_system = get_parent().get_node_or_null("DropSystem")
@onready var combat_system = get_parent().get_node_or_null("CombatSystem")
@onready var base_system = get_parent().get_node_or_null("BaseSystem")

@onready var player_sprite = get_node_or_null("PlayerSprite")
@onready var collision_shape = get_node_or_null("CollisionShape2D")

func _ready():
	if player_stats != null:
		player_stats.died.connect(_on_player_died)

	call_deferred("_finish_ready")

func _finish_ready():
	if hotbar_ui != null:
		hotbar_ui.set_selected_slot(selected_slot_index)

	if player_sprite != null:
		player_sprite.scale = Vector2(sprite_scale, sprite_scale)

	update_animation(false, Vector2.DOWN)

	update_animation(false, Vector2.DOWN)

func _physics_process(_delta):
	if controls_locked:
		velocity = Vector2.ZERO
		move_and_slide()
		update_animation(false, last_move_direction)
		return

	var direction = Vector2.ZERO

	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		direction.y -= 1

	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		direction.y += 1

	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction.x -= 1

	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction.x += 1

	var is_moving := false

	if direction.length() > 0:
		direction = direction.normalized()
		last_move_direction = get_cardinal_direction(direction)
		is_moving = true

	var current_speed = speed

	if is_ghost:
		current_speed = ghost_speed

	velocity = direction * current_speed
	move_and_slide()

	update_animation(is_moving, last_move_direction)

func get_cardinal_direction(direction: Vector2) -> Vector2:
	if abs(direction.x) > abs(direction.y):
		return Vector2(sign(direction.x), 0)

	return Vector2(0, sign(direction.y))

func update_animation(is_moving: bool, direction: Vector2):
	if player_sprite == null:
		return

	if direction.x != 0:
		player_sprite.flip_h = direction.x < 0

		if is_moving:
			play_animation_if_needed("walk_side")
		else:
			play_animation_if_needed("idle_side")

		return

	player_sprite.flip_h = false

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
	if player_sprite == null:
		return

	if player_sprite.animation != animation_name:
		player_sprite.play(animation_name)
		return

	if not player_sprite.is_playing():
		player_sprite.play(animation_name)

func _unhandled_input(event):
	if event is InputEventKey:
		if event.pressed and not event.echo:
			var number_key = event.keycode

			if number_key < KEY_1 or number_key > KEY_8:
				number_key = event.physical_keycode

			if number_key >= KEY_1 and number_key <= KEY_8:
				select_slot(number_key - KEY_1)

			if controls_locked:
				return

			if is_ghost:
				return

			if key_matches(event, KEY_E):
				if not interact_nearest_object():
					collect_nearest_resource()

			if key_matches(event, KEY_SPACE):
				attack()

			if key_matches(event, KEY_C):
				toggle_crafting_menu()

			if key_matches(event, KEY_R):
				use_selected_item()

			if key_matches(event, KEY_Q):
				drop_selected_item()

			if key_matches(event, KEY_B):
				craft_wood_wall()

			if key_matches(event, KEY_F):
				place_selected_item()

func key_matches(event: InputEventKey, key_code: Key) -> bool:
	return event.keycode == key_code or event.physical_keycode == key_code

func select_slot(index: int):
	if inventory == null:
		return

	if index < 0:
		return

	if index >= inventory.slot_count:
		return

	selected_slot_index = index

	if hotbar_ui != null:
		hotbar_ui.set_selected_slot(selected_slot_index)

func collect_nearest_resource():
	if inventory == null:
		push_error("Player не нашёл Inventory.")
		return

	var nearest_resource = null
	var nearest_distance = 999999.0

	for resource in get_tree().get_nodes_in_group("resource"):
		var distance = global_position.distance_to(resource.global_position)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_resource = resource

	if nearest_resource == null:
		return

	if nearest_distance > nearest_resource.collect_distance:
		return

	if nearest_resource.has_method("can_be_collected"):
		if not nearest_resource.can_be_collected():
			return

	if not inventory.can_add_item(nearest_resource.resource_id, nearest_resource.amount):
		return

	var loot = nearest_resource.collect()

	if loot.is_empty():
		return

	inventory.add_item(
		loot["id"],
		loot["title"],
		loot["amount"]
	)

func interact_nearest_object() -> bool:
	var nearest_object = null
	var nearest_distance = 999999.0

	for object in get_tree().get_nodes_in_group("interactable"):
		if object == null:
			continue

		if not object.has_method("interact"):
			continue

		var distance = global_position.distance_to(object.global_position)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_object = object

	if nearest_object == null:
		return false

	var distance_limit = 90.0

	var object_distance = nearest_object.get("interact_distance")
	if object_distance != null:
		distance_limit = float(object_distance)

	if nearest_distance > distance_limit:
		return false

	nearest_object.interact(self)
	return true

func craft_wood_wall():
	if crafting_system == null:
		push_error("Player не нашёл CraftingSystem.")
		return

	crafting_system.craft_wood_wall()

func place_selected_item():
	if building_system == null:
		push_error("Player не нашёл BuildingSystem.")
		return

	building_system.place_selected_slot(selected_slot_index, last_move_direction)

func use_selected_item():
	if item_use_system == null:
		push_error("Player не нашёл ItemUseSystem.")
		return

	item_use_system.use_selected_slot(selected_slot_index)

func drop_selected_item():
	if drop_system == null:
		push_error("Player не нашёл DropSystem.")
		return

	drop_system.drop_one_from_slot(selected_slot_index, last_move_direction)

func attack():
	if combat_system == null:
		push_error("Player не нашёл CombatSystem.")
		return

	combat_system.player_attack(last_move_direction)

func toggle_crafting_menu():
	if crafting_ui == null:
		push_error("Player не нашёл CraftingUI.")
		return

	crafting_ui.toggle()

func _on_player_died():
	controls_locked = true
	velocity = Vector2.ZERO
	update_animation(false, last_move_direction)

func enter_ghost_mode():
	controls_locked = false
	is_ghost = true

	if inventory != null:
		inventory.reset_to_base_slots()

	if player_stats != null:
		player_stats.clear_armor()

	if player_sprite != null:
		player_sprite.modulate = Color(0.5, 0.9, 1.0, 0.45)

	if collision_shape != null:
		collision_shape.set_deferred("disabled", true)

func respawn_player():
	controls_locked = false
	is_ghost = false
	if base_system != null:
		global_position = base_system.get_respawn_position()
	else:
		global_position = Vector2.ZERO
	selected_slot_index = 0

	if inventory != null:
		inventory.reset_to_base_slots()

	if player_stats != null:
		player_stats.clear_armor()

	if hotbar_ui != null:
		hotbar_ui.set_selected_slot(selected_slot_index)

	if player_sprite != null:
		player_sprite.modulate = Color(1, 1, 1, 1)

	if collision_shape != null:
		collision_shape.set_deferred("disabled", false)

	if player_stats != null:
		player_stats.respawn()

	update_animation(false, Vector2.DOWN)
