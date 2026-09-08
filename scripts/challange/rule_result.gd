extends RefCounted
class_name RuleResult


var instruction: String
var correct_index: int


func _init(
	new_instruction: String,
	new_correct_index: int
) -> void:
	instruction = new_instruction
	correct_index = new_correct_index
