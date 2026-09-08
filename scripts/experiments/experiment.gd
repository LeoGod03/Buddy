extends RefCounted
class_name Experiment


var description: String = "Sin experimento"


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
