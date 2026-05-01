extends Node

func get_respawn_position() -> Vector2:
	var beds = get_tree().get_nodes_in_group("base_marker")

	if beds.is_empty():
		return Vector2.ZERO

	return beds[0].global_position + Vector2(0, 48)
