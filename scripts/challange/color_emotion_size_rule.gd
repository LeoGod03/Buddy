extends ChallengeRule

class_name ColorEmotionSizeRule


func create_request(difficulty: int) -> RuleRequest:
	var selected_color: CreatureData.CreatureColor = (
		CreatureData.CreatureColor.values().pick_random()
	)

	var selected_emotion: CreatureData.CreatureEmotion = (
		CreatureData.CreatureEmotion.values().pick_random()
	)

	var selected_size: CreatureData.CreatureSize = (
		CreatureData.CreatureSize.values().pick_random()
	)

	var adjusted_time_limit: float = time_limit

	match difficulty:
		1, 2:
			adjusted_time_limit = time_limit
		3:
			adjusted_time_limit = time_limit - 0.5
		4:
			adjusted_time_limit = time_limit - 1.0
		5:
			adjusted_time_limit = time_limit - 1.5

	adjusted_time_limit = maxf(
		adjusted_time_limit,
		2.5
	)
	var instruction_name := tr("instruction_triple.select")
	
	var instruction: String = (
		instruction_name
		% [
			RuleGenerator.color_name(selected_color),
			RuleGenerator.emotion_name(selected_emotion),
			RuleGenerator.size_name(selected_size)
		]
	)

	var request := RuleRequest.new(
		RuleRequest.RuleType.COLOR_EMOTION_SIZE,
		instruction,
		adjusted_time_limit
	)

	request.target_color = selected_color
	request.target_emotion = selected_emotion
	request.target_size = selected_size

	return request
