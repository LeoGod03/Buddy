extends Experiment
class_name MemoryExperiment


var previous_reaction_time: float = 0.0

const REQUIRED_IMPROVEMENT := 0.35


func _init() -> void:
	description = "Comprobar si el jugador recuerda la disposición."


func apply(
	request: RuleRequest,
	hints: GenerationHints
) -> void:
	# La ronda deberá reutilizar la anterior.
	hints.repeat_previous_layout = true


func evaluate(
	selected_index: int,
	correct_index: int
) -> bool:
	return false


func evaluate_memory(
	new_reaction_time: float
) -> bool:

	if previous_reaction_time <= 0.0:
		return false

	var improvement := (
		previous_reaction_time - new_reaction_time
	)

	return improvement >= REQUIRED_IMPROVEMENT
