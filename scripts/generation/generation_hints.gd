extends RefCounted
class_name GenerationHints


var preferred_correct_position: int = -1

var preferred_color: Variant = null
var preferred_emotion: Variant = null
var preferred_size: Variant = null
var repeat_previous_layout: bool = false

func has_preferred_position() -> bool:
	return preferred_correct_position >= 0


func clear() -> void:
	preferred_correct_position = -1

	preferred_color = null
	preferred_emotion = null
	preferred_size = null
