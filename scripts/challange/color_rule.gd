extends ChallengeRule
class_name ColorRule


func create_request(difficulty: int) -> RuleRequest:
	var selected_color: CreatureData.CreatureColor = (
		CreatureData.CreatureColor.values().pick_random()
	)

	var inverted_probability: float = 0.0

	match difficulty:
		1:
			inverted_probability = 0.0
		2:
			inverted_probability = 0.10
		3:
			inverted_probability = 0.20
		4:
			inverted_probability = 0.35
		5:
			inverted_probability = 0.50

	var inverted: bool = randf() < inverted_probability

	var instruction: String = _instruction_from_color(
		selected_color,
		inverted
	)

	var adjusted_time_limit: float = time_limit

	match difficulty:
		1:
			adjusted_time_limit = time_limit
		2:
			adjusted_time_limit = time_limit - 0.5
		3:
			adjusted_time_limit = time_limit - 1.0
		4:
			adjusted_time_limit = time_limit - 1.5
		5:
			adjusted_time_limit = time_limit - 2.0

	adjusted_time_limit = get_adjusted_time_limit(difficulty)
	print(
		"Dificultad: ",
		difficulty,
		" | Tiempo: ",
		adjusted_time_limit,
		" | Invertida: ",
		inverted
	)
	var request := RuleRequest.new(
		RuleRequest.RuleType.COLOR,
		instruction,
		adjusted_time_limit
	)

	request.target_color = selected_color
	request.inverted = inverted

	return request


func _instruction_from_color(
	color: CreatureData.CreatureColor,
	inverted: bool
) -> String:

	var color_name = RuleGenerator.color_name(color)

	if inverted:
		return tr("instruction.dont_select") % color_name

	return tr("instruction.select") % color_name
