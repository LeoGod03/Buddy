extends Experiment
class_name NoExperiment


func _init() -> void:
	description = "Ronda normal"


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
