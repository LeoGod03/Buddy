extends Node
class_name ChallengeManager

@export var rules: Array[ChallengeRule]


func get_random_rule(difficulty: int) -> ChallengeRule:
	var available_rules: Array[ChallengeRule] = []

	for rule in rules:
		if difficulty >= rule.minimum_difficulty:
			available_rules.append(rule)

	if available_rules.is_empty():
		return null

	return available_rules.pick_random()

func get_current_difficulty(score: int) -> int:

	if score < 6:
		return 1

	if score < 14:
		return 2

	if score < 24:
		return 3

	if score < 38:
		return 4

	return 5
