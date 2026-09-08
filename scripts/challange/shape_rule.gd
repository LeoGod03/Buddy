extends ChallengeRule
class_name ShapeRule


func create_request(difficulty: int) -> RuleRequest:
	var selected_shape: CreatureData.CreatureShape = (
		CreatureData.CreatureShape.values().pick_random()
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

	var instruction: String = _instruction_from_shape(
		selected_shape,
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

	adjusted_time_limit = maxf(
		adjusted_time_limit,
		2.0
	)

	var request := RuleRequest.new(
		RuleRequest.RuleType.SHAPE,
		instruction,
		adjusted_time_limit
	)

	request.target_shape = selected_shape
	request.inverted = inverted

	return request


func _instruction_from_shape(
	shape: CreatureData.CreatureShape,
	inverted: bool
) -> String:

	var shape_name := RuleGenerator.shape_name(shape)

	if inverted:
		return tr("instruction.dont_select") % shape_name

	return tr("instruction.select") % shape_name
