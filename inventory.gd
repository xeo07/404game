extends Node

signal changed

@export var base_slot_count: int = 8
@export var slot_count: int = 8
@export var max_stack: int = 50

var slots: Array = []

func _ready():
	setup_slots()
	changed.emit()

func setup_slots():
	slot_count = base_slot_count
	slots.clear()

	for i in range(slot_count):
		slots.append(null)

func can_add_item(item_id: String, amount: int) -> bool:
	var remaining = amount

	for slot in slots:
		if slot != null and slot["id"] == item_id:
			var free_space = max_stack - int(slot["amount"])
			remaining -= free_space

			if remaining <= 0:
				return true

	for slot in slots:
		if slot == null:
			remaining -= max_stack

			if remaining <= 0:
				return true

	return false

func add_item(item_id: String, item_title: String, amount: int) -> bool:
	if not can_add_item(item_id, amount):
		return false

	var remaining = amount

	for i in range(slots.size()):
		var slot = slots[i]

		if slot != null and slot["id"] == item_id and slot["amount"] < max_stack:
			var free_space = max_stack - int(slot["amount"])
			var amount_to_add = min(remaining, free_space)

			slot["amount"] += amount_to_add
			slots[i] = slot

			remaining -= amount_to_add

			if remaining <= 0:
				break

	for i in range(slots.size()):
		if remaining <= 0:
			break

		if slots[i] == null:
			var amount_to_add = min(remaining, max_stack)

			slots[i] = {
				"id": item_id,
				"title": item_title,
				"amount": amount_to_add
			}

			remaining -= amount_to_add

	changed.emit()
	return true

func get_slot(index: int):
	if index < 0 or index >= slots.size():
		return null

	return slots[index]

func remove_from_slot(index: int, amount: int) -> bool:
	if index < 0 or index >= slots.size():
		return false

	var slot = slots[index]

	if slot == null:
		return false

	if slot["amount"] < amount:
		return false

	slot["amount"] -= amount

	if slot["amount"] <= 0:
		slots[index] = null
	else:
		slots[index] = slot

	changed.emit()
	return true

func get_total_item_count(item_id: String) -> int:
	var total := 0

	for slot in slots:
		if slot != null and slot["id"] == item_id:
			total += int(slot["amount"])

	return total

func remove_item(item_id: String, amount: int) -> bool:
	if get_total_item_count(item_id) < amount:
		return false

	var remaining = amount

	for i in range(slots.size()):
		var slot = slots[i]

		if slot != null and slot["id"] == item_id:
			var take_amount = min(remaining, int(slot["amount"]))

			slot["amount"] -= take_amount
			remaining -= take_amount

			if slot["amount"] <= 0:
				slots[i] = null
			else:
				slots[i] = slot

			if remaining <= 0:
				break

	changed.emit()
	return true
	
func clear_all():
	for i in range(slots.size()):
		slots[i] = null

	changed.emit()

func add_slots(amount: int):
	slot_count += amount

	for i in range(amount):
		slots.append(null)

	changed.emit()

func reset_to_base_slots():
	slot_count = base_slot_count
	slots.clear()

	for i in range(slot_count):
		slots.append(null)

	changed.emit()
