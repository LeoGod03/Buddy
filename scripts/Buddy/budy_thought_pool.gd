extends RefCounted
class_name BuddyThoughtPool


var thoughts: Array[BuddyThought] = []


func add(thought: BuddyThought) -> void:
	if thought == null:
		return

	if thought.key == &"":
		return

	if thought.is_expired():
		return

	var existing := _find_by_key(thought.key)

	if existing != null:
		existing.priority = max(
			existing.priority,
			thought.priority
		)

		existing.remaining_rounds = max(
			existing.remaining_rounds,
			thought.remaining_rounds
		)

		return

	thoughts.append(thought)


func add_all(
	new_thoughts: Array[BuddyThought]
) -> void:
	for thought in new_thoughts:
		add(thought)


func advance_round() -> void:
	for thought in thoughts:
		thought.advance_round()

	_remove_expired()


func pick_best(
	excluded_keys: Array[StringName] = []
) -> BuddyThought:
	var best_candidates: Array[BuddyThought] = []
	var highest_priority := -1

	for thought in thoughts:
		if thought.is_expired():
			continue

		if thought.key in excluded_keys:
			continue

		if thought.priority > highest_priority:
			highest_priority = thought.priority

			best_candidates.clear()
			best_candidates.append(thought)

		elif thought.priority == highest_priority:
			best_candidates.append(thought)

	if best_candidates.is_empty():
		return null

	return best_candidates.pick_random()


func remove(thought: BuddyThought) -> void:
	if thought == null:
		return

	thoughts.erase(thought)


func remove_by_key(key: StringName) -> void:
	var thought := _find_by_key(key)

	if thought != null:
		thoughts.erase(thought)


func has(key: StringName) -> bool:
	return _find_by_key(key) != null


func clear() -> void:
	thoughts.clear()


func _find_by_key(
	key: StringName
) -> BuddyThought:
	for thought in thoughts:
		if thought.key == key:
			return thought

	return null


func _remove_expired() -> void:
	for index in range(
		thoughts.size() - 1,
		-1,
		-1
	):
		if thoughts[index].is_expired():
			thoughts.remove_at(index)
