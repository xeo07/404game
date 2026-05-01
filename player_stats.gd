extends Node

signal changed
signal died
signal respawned

@export var max_health: float = 100.0
@export var max_hunger: float = 100.0

@export var hunger_loss_per_second: float = 0.5
@export var health_loss_when_starving: float = 5.0

var health: float
var hunger: float
var is_dead: bool = false
var armor_name: String = ""
var damage_reduction: float = 0.0

func _ready():
	respawn()

func _process(delta):
	if is_dead:
		return

	hunger -= hunger_loss_per_second * delta

	if hunger < 0:
		hunger = 0

	if hunger <= 0:
		health -= health_loss_when_starving * delta

	if health < 0:
		health = 0

	changed.emit()

	if health <= 0:
		die()

func die():
	if is_dead:
		return

	is_dead = true
	health = 0
	changed.emit()
	died.emit()

func respawn():
	is_dead = false
	health = max_health
	hunger = max_hunger
	changed.emit()
	respawned.emit()

func restore_hunger(amount: float):
	if is_dead:
		return

	hunger += amount

	if hunger > max_hunger:
		hunger = max_hunger

	changed.emit()

func take_damage(amount: float):
	if is_dead:
		return

	var final_damage = amount * (1.0 - damage_reduction)

	health -= final_damage

	if health < 0:
		health = 0

	changed.emit()

	if health <= 0:
		die()
		
func equip_armor(new_armor_name: String, new_damage_reduction: float):
	armor_name = new_armor_name
	damage_reduction = new_damage_reduction
	changed.emit()

func clear_armor():
	armor_name = ""
	damage_reduction = 0.0
	changed.emit()
