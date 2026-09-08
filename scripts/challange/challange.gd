extends Resource
class_name Challenge


@export var instruction: String
@export var rule: ChallengeRule

@export var inverted: bool = false
@export var time_limit: float = 5.0
@export var difficulty: int = 1
