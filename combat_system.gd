extends Node2D

@export var player_path: NodePath = NodePath("../Player")
@export var inventory_path: NodePath = NodePath("../Inventory")

@export var attack_range: float = 70.0

@export var unarmed_damage: float = 10.0
@export var resource_damage: float = 25.0

@onready var player = get_node_or_null(player_path)
@onready var inventory = get_node_or_null(inventory_path)

var weapon_damage := {
	"club": 18.0,
	"wooden_sword": 25.0,
	"stone_sword": 35.0,
	"iron_sword": 50.0
}

func player_attack(direction: Vector2):
	if player == null:
		push_error("CombatSystem не нашёл Player.")
		return

	if direction == Vector2.ZERO:
		direction = Vector2.DOWN

	var enemy_target = find_target_in_group(direction, "enemy")

	if enemy_target != null:
		if enemy_target.has_method("take_damage"):
			enemy_target.take_damage(get_current_weapon_damage())

		show_attack_effect(direction, true)
		return

	var animal_target = find_target_in_group(direction, "animal")

	if animal_target != null:
		if animal_target.has_method("take_damage"):
			animal_target.take_damage(get_current_weapon_damage())

		show_attack_effect(direction, true)
		return

	var resource_target = find_target_in_group(direction, "harvestable")

	if resource_target != null:
		if resource_target.has_method("take_damage"):
			resource_target.take_damage(get_current_resource_damage())

		show_attack_effect(direction, true)
		return

	var block_target = find_target_in_group(direction, "breakable_block")

	if block_target != null:
		if block_target.has_method("take_damage"):
			block_target.take_damage(get_current_resource_damage())

		show_attack_effect(direction, true)
		return

	show_attack_effect(direction, false)

func get_selected_item_id() -> String:
	if inventory == null:
		return ""

	if player == null:
		return ""

	var selected_index = int(player.get("selected_slot_index"))
	var slot = inventory.get_slot(selected_index)

	if slot == null:
		return ""

	return str(slot["id"])

func get_current_weapon_damage() -> float:
	var item_id = get_selected_item_id()

	if weapon_damage.has(item_id):
		return weapon_damage[item_id]

	return unarmed_damage

func get_current_resource_damage() -> float:
	var item_id = get_selected_item_id()

	if weapon_damage.has(item_id):
		return max(resource_damage, weapon_damage[item_id])

	return resource_damage

func find_target_in_group(direction: Vector2, group_name: String):
	var nearest_target = null
	var nearest_distance = 999999.0

	for target in get_tree().get_nodes_in_group(group_name):
		if target == null:
			continue

		var distance = player.global_position.distance_to(target.global_position)

		if distance > attack_range:
			continue

		var direction_to_target = player.global_position.direction_to(target.global_position)
		var dot = direction.normalized().dot(direction_to_target.normalized())

		if dot < 0.35:
			continue

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_target = target

	return nearest_target

func show_attack_effect(direction: Vector2, hit: bool):
	if player == null:
		return

	var effect = Polygon2D.new()

	var center = player.global_position + direction * 38.0

	effect.global_position = center
	effect.polygon = PackedVector2Array([
		Vector2(-22, -22),
		Vector2(22, -22),
		Vector2(22, 22),
		Vector2(-22, 22)
	])

	if hit:
		effect.color = Color(1.0, 0.9, 0.2, 0.55)
	else:
		effect.color = Color(1.0, 1.0, 1.0, 0.25)

	effect.z_index = 10
	add_child(effect)

	await get_tree().create_timer(0.12).timeout

	if effect != null:
		effect.queue_free()
