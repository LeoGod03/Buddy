extends ChallengeRule
class_name SizeRule


func create_request(difficulty: int) -> RuleRequest:
	var selected_size: CreatureData.CreatureSize = (
		CreatureData.CreatureSize.values().pick_random()
	)

	var inverted_probability := 0.0

	match difficulty:
		1:
			inverted_probability = 0.0
		2:
			inverted_probability = 0.0
		3:
			inverted_probability = 0.10
		4:
			inverted_probability = 0.25
		5:
			inverted_probability = 0.40

	var inverted := randf() < inverted_probability

	var instruction := _instruction_from_size(
		selected_size,
		inverted
	)

	var request := RuleRequest.new(
		RuleRequest.RuleType.SIZE,
		instruction,
		get_adjusted_time_limit(difficulty)
	)

	request.target_size = selected_size
	request.inverted = inverted

	return request


func _instruction_from_size(
	size: CreatureData.CreatureSize,
	inverted: bool
) -> String:

	var size_key := ""

	match size:
		CreatureData.CreatureSize.SMALL:
			size_key = "size.small"

		CreatureData.CreatureSize.MEDIUM:
			size_key = "size.medium"

		CreatureData.CreatureSize.LARGE:
			size_key = "size.large"

	var size_name := tr(size_key)

	if inverted:
		return tr("instruction.dont_select") % size_name

	return tr("instruction.select") % size_name
