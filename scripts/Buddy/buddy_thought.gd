extends RefCounted
class_name BuddyThought


var key: StringName
var priority: int
var remaining_rounds: int


func _init(
	dialogue_key: StringName,
	thought_priority: int,
	lifetime: int
) -> void:
	key = dialogue_key
	priority = thought_priority
	remaining_rounds = lifetime


func advance_round() -> void:
	remaining_rounds -= 1


func is_expired() -> bool:
	return remaining_rounds <= 0
