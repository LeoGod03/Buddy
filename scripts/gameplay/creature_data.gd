extends Resource
class_name CreatureData


enum CreatureColor {
	RED,
	BLUE,
	GREEN,
	YELLOW,
	PURPLE,
	ORANGE,
	PINK,
	BROWN,
	WHITE
}


enum CreatureSize {
	SMALL,
	MEDIUM,
	LARGE
}


enum CreatureEmotion {
	NEUTRAL,
	HAPPY,
	SAD,
	ANGRY,
	SURPRISED,
	MOCKING
}

enum CreatureShape {
	BUDDY,
	SQUARE,
	CIRCLE,
	OCTAGON,
	TRAPEZOID
}

@export_category("Identity")
@export var display_name: String = "Creature"


@export_category("Visual attributes")
@export var color: CreatureColor = CreatureColor.BLUE
@export var size: CreatureSize = CreatureSize.MEDIUM
@export var emotion: CreatureEmotion = CreatureEmotion.HAPPY
@export var shape: CreatureShape = CreatureShape.BUDDY

func duplicate_data() -> CreatureData:

	var copy := CreatureData.new()

	copy.display_name = display_name
	copy.color = color
	copy.emotion = emotion
	copy.size = size
	copy.shape = shape

	return copy
