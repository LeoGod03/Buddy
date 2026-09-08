extends Resource
class_name ChallengeRule


@export_category("Configuration")
@export var difficulty: int = 1
@export var time_limit: float = 6.0
@export var minimum_difficulty: int = 1

func create_request(difficulty: int) -> RuleRequest:
	push_error(
		"create_request() debe implementarse en la regla concreta."
	)

	return null

func get_adjusted_time_limit(difficulty: int) -> float:
	return maxf(
		time_limit - (difficulty - 1) * 0.5,
		4.0
	)
