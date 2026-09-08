extends RefCounted
class_name PlayerHypothesis


var impulsive: float = 0.0
var analytical: float = 0.0


func update_after_round(
	is_correct: bool,
	reaction_time: float
) -> void:

	if reaction_time < 0.50:
		impulsive += 1.0

		if not is_correct:
			impulsive += 0.5

		analytical -= 0.25

	elif reaction_time > 1.40:
		analytical += 1.0

		if is_correct:
			analytical += 0.5

		impulsive -= 0.25

	_clamp_values()


func _clamp_values() -> void:
	impulsive = clampf(impulsive, 0.0, 10.0)
	analytical = clampf(analytical, 0.0, 10.0)


func get_dominant_trait() -> String:
	var difference := absf(impulsive - analytical)

	if difference < 1.5:
		return "UNKNOWN"

	if impulsive > analytical:
		return "IMPULSIVE"

	return "ANALYTICAL"


func get_confidence() -> float:
	return absf(impulsive - analytical)
