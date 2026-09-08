extends RefCounted
class_name ColorStats


var reaction_times: Array[float] = []

var successes: int = 0
var failures: int = 0


func register_attempt(
	reaction_time: float,
	success: bool
) -> void:

	reaction_times.append(reaction_time)

	if success:
		successes += 1
	else:
		failures += 1


func get_average_reaction_time() -> float:

	if reaction_times.is_empty():
		return 0.0

	var total := 0.0

	for time in reaction_times:
		total += time

	return total / reaction_times.size()
