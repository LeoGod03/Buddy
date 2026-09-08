extends Experiment
class_name VisualDifficultyExperiment


enum VisualType {
	COLOR,
	EMOTION,
	SIZE
}

var expected_type: VisualType


func _init(type: VisualType):

	expected_type = type

	match type:

		VisualType.COLOR:
			description = "Comprobar si los colores cuestan más."

		VisualType.EMOTION:
			description = "Comprobar si las emociones cuestan más."

		VisualType.SIZE:
			description = "Comprobar si los tamaños cuestan más."
			
			
func evaluate_profile(
	profile: PlayerProfile
) -> bool:

	return profile.get_hardest_visual_type() == expected_type
