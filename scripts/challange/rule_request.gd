extends RefCounted
class_name RuleRequest


enum RuleType {
	COLOR,
	EMOTION,
	SIZE,
	SHAPE,
	COLOR_EMOTION,
	COLOR_SIZE,
	EMOTION_SIZE,

	COLOR_EMOTION_SIZE
}

var rule_type: RuleType
var instruction: String
var time_limit: float
var inverted: bool = false


var target_color: CreatureData.CreatureColor
var target_emotion: CreatureData.CreatureEmotion
var target_size: CreatureData.CreatureSize
var target_shape: CreatureData.CreatureShape

func _init(
	new_rule_type: RuleType,
	new_instruction: String,
	new_time_limit: float = 5.0
) -> void:
	rule_type = new_rule_type
	instruction = new_instruction
	time_limit = new_time_limit
