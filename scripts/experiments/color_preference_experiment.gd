extends Experiment
class_name ColorPreferenceExperiment


var observed_color: CreatureData.CreatureColor


func _init(
	color: CreatureData.CreatureColor = CreatureData.CreatureColor.RED
) -> void:

	observed_color = color

	description = (
		"Comprobar si el jugador tiene dificultad con el color %s."
		% _color_name(color)
	)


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


func evaluate_color(
	player_profile: PlayerProfile
) -> bool:

	var slowest := player_profile.get_slowest_color()

	return slowest == observed_color


func _color_name(
	color: CreatureData.CreatureColor
) -> String:

	match color:
		CreatureData.CreatureColor.RED:
			return "rojo"

		CreatureData.CreatureColor.BLUE:
			return "azul"

		CreatureData.CreatureColor.GREEN:
			return "verde"

		CreatureData.CreatureColor.YELLOW:
			return "amarillo"

		CreatureData.CreatureColor.PURPLE:
			return "morado"

	return "desconocido"
