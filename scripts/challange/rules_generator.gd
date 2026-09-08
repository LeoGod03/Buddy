extends Node
class_name RulesGenerator

func color_name(
	color: CreatureData.CreatureColor
) -> String:
	
	
	var color_key = ""
	match color:
		CreatureData.CreatureColor.RED:
			color_key = "color.red"

		CreatureData.CreatureColor.BLUE:
			color_key = "color.blue"

		CreatureData.CreatureColor.GREEN:
			color_key = "color.green"

		CreatureData.CreatureColor.YELLOW:
			color_key = "color.yellow"

		CreatureData.CreatureColor.PURPLE:
			color_key = "color.purple"

		CreatureData.CreatureColor.ORANGE:
			color_key = "color.orange"

		CreatureData.CreatureColor.PINK:
			color_key = "color.pink"

		CreatureData.CreatureColor.BROWN:
			color_key = "color.brown"

		CreatureData.CreatureColor.WHITE:
			color_key = "color.white"

	if color_key == "":
		color_key = "default.question"

	return tr(color_key)


func size_name(
	size: CreatureData.CreatureSize
) -> String:
	
	var size_key = ""
	match size:
		CreatureData.CreatureSize.SMALL:
			size_key = "size.small"

		CreatureData.CreatureSize.MEDIUM:
			size_key = "size.medium"

		CreatureData.CreatureSize.LARGE:
			size_key = "size.large"

	if size_key == "":
		size_key = "default.question"
	
	return tr(size_key)


func emotion_name(
	emotion: CreatureData.CreatureEmotion
) -> String:
	
	var emotion_key = ""
	match emotion:
		CreatureData.CreatureEmotion.NEUTRAL:
			emotion_key = "emotion.neutral"

		CreatureData.CreatureEmotion.HAPPY:
			emotion_key = "emotion.happy"

		CreatureData.CreatureEmotion.SAD:
			emotion_key = "emotion.sad"

		CreatureData.CreatureEmotion.ANGRY:
			emotion_key = "emotion.angry"

		CreatureData.CreatureEmotion.SURPRISED:
			emotion_key = "emotion.surprised"
		
		CreatureData.CreatureEmotion.MOCKING:
			emotion_key = "emotion.mocking"

	if emotion_key == "":
		emotion_key = "default.question"
		
	return tr(emotion_key)


func shape_name(
	shape: CreatureData.CreatureShape
) -> String:
	var shape_key = ""
	match shape:
		CreatureData.CreatureShape.BUDDY:
			shape_key = "shape.buddy"

		CreatureData.CreatureShape.SQUARE:
			shape_key = "shape.square"

		CreatureData.CreatureShape.CIRCLE:
			shape_key = "shape.circle"

		CreatureData.CreatureShape.OCTAGON:
			shape_key = "shape.octagon"

		CreatureData.CreatureShape.TRAPEZOID:
			shape_key = "shape.trapezoid"

	if shape_key == "":
		shape_key = "default.question"
	
	return tr(shape_key)
