extends ChallengeRule
class_name ExpressionRule


func create_request(difficulty: int) -> RuleRequest:
	var emotion: CreatureData.CreatureEmotion = (
		CreatureData.CreatureEmotion.values().pick_random()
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

	var adjusted_time_limit := get_adjusted_time_limit(difficulty)

	var instruction := _instruction_from_emotion(
		emotion,
		inverted
	)

	var request := RuleRequest.new(
		RuleRequest.RuleType.EMOTION,
		instruction,
		adjusted_time_limit
	)

	request.target_emotion = emotion
	request.inverted = inverted

	return request


func _instruction_from_emotion(
	emotion: CreatureData.CreatureEmotion,
	inverted: bool
) -> String:

	var emotion_name = RuleGenerator.emotion_name(emotion)

	if inverted:
		return tr("instruction.dont_select") % emotion_name

	return tr("instruction.select") % emotion_name
