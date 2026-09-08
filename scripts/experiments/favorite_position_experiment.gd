extends Experiment
class_name FavoritePositionExperiment


var preferred_position: int


func _init(position: int) -> void:
	preferred_position = position
	description = "Comprobar la posición favorita del jugador."


func apply(
	request: RuleRequest,
	hints: GenerationHints
) -> void:
	hints.preferred_correct_position = preferred_position


func evaluate(
	selected_index: int,
	correct_index: int
) -> bool:
	return (
		selected_index == preferred_position
		and correct_index == preferred_position
	)
