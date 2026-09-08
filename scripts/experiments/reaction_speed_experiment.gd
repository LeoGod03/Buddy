extends Experiment
class_name ReactionSpeedExperiment

const IMPULSIVE_TIME := 0.45


func _init() -> void:
	description = "Comprobar si el jugador responde por impulso."


func apply(
	request: RuleRequest,
	hints: GenerationHints
) -> void:
	pass


func evaluate(
	selected_index: int,
	correct_index: int
) -> bool:
	return false


func evaluate_reaction_time(
	reaction_time: float
) -> bool:
	return reaction_time <= IMPULSIVE_TIME
