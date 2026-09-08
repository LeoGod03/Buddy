extends Node
class_name PlayerProfile

var nickname: String
var sex: String
var age_range: String
var position_selections: Array[int] = [0, 0, 0, 0]
var reaction_times: Array[float] = []
var color_stats := {}
var emotion_stats := {}
var size_stats := {}

func _init() -> void:

	for color in CreatureData.CreatureColor.values():
		color_stats[color] = ColorStats.new()
		
	for emotion in CreatureData.CreatureEmotion.values():
		emotion_stats[emotion] = ColorStats.new()

	for size in CreatureData.CreatureSize.values():
		size_stats[size] = ColorStats.new()

func register_position(position_index: int) -> void:
	if position_index < 0 or position_index >= position_selections.size():
		push_warning(
			"Índice de posición inválido: " + str(position_index)
		)
		return

	position_selections[position_index] += 1

	print("Selecciones por posición: ", position_selections)

func register_reaction_time(time: float) -> void:
	reaction_times.append(time)

	print("Tiempo:", snappedf(time, 0.01))
		
func get_average_reaction_time() -> float:
	if reaction_times.is_empty():
		return 0.0

	var total := 0.0

	for reaction_time in reaction_times:
		total += reaction_time

	return total / reaction_times.size()

func get_favorite_position() -> int:
	if position_selections.is_empty():
		return -1

	var favorite_index := 0
	var highest_amount := position_selections[0]

	for index in range(1, position_selections.size()):
		if position_selections[index] > highest_amount:
			highest_amount = position_selections[index]
			favorite_index = index

	return favorite_index

func get_total_selections() -> int:
	var total := 0

	for amount in position_selections:
		total += amount

	return total

func get_buddy_comment() -> String:
	var total_selections := get_total_selections()

	if total_selections < 3:
		return ""

	var average_time := get_average_reaction_time()

	if average_time > 0.0 and average_time < 0.45:
		return "Decides muy rápido..."

	if average_time > 1.5:
		return "Te lo estás pensando demasiado."

	if total_selections >= 5:
		var favorite_position := get_favorite_position()
		var favorite_amount := position_selections[favorite_position]

		if favorite_amount >= 3:
			return _get_position_comment(favorite_position)

	return ""
	
func _get_position_comment(position_index: int) -> String:
	match position_index:
		0:
			return "Siempre miras arriba a la izquierda."
		1:
			return "Te gusta esa esquina de arriba."
		2:
			return "Siempre terminas mirando abajo a la izquierda."
		3:
			return "Esa esquina inferior te llama mucho."
		_:
			return ""

func has_clear_favorite_position() -> bool:
	var total_selections := get_total_selections()

	if total_selections < 5:
		return false

	var favorite_position := get_favorite_position()

	if favorite_position < 0:
		return false

	var favorite_amount := (
		position_selections[favorite_position]
	)

	return favorite_amount >= 3

func register_color_attempt(
	color: CreatureData.CreatureColor,
	reaction_time: float,
	success: bool
) -> void:

	color_stats[color].register_attempt(
		reaction_time,
		success
	)

func get_slowest_color() -> CreatureData.CreatureColor:

	var slowest_color := CreatureData.CreatureColor.RED
	var slowest_time := -1.0

	for color in color_stats.keys():

		var average :float = color_stats[color].get_average_reaction_time()

		if average <= 0.0:
			continue

		if average > slowest_time:
			slowest_time = average
			slowest_color = color

	return slowest_color

func get_color_average_time(
	color: CreatureData.CreatureColor
) -> float:

	if not color_stats.has(color):
		return 0.0

	return color_stats[color].get_average_reaction_time()

func register_emotion_attempt(
	emotion: CreatureData.CreatureEmotion,
	reaction_time: float,
	success: bool
) -> void:

	emotion_stats[emotion].register_attempt(
		reaction_time,
		success
	)
	
func register_size_attempt(
	size: CreatureData.CreatureSize,
	reaction_time: float,
	success: bool
) -> void:

	size_stats[size].register_attempt(
		reaction_time,
		success
	)
	
func get_slowest_emotion() -> CreatureData.CreatureEmotion:

	var slowest_emotion := CreatureData.CreatureEmotion.NEUTRAL
	var slowest_time := -1.0

	for emotion in emotion_stats.keys():

		var average: float = emotion_stats[emotion].get_average_reaction_time()

		if average <= 0.0:
			continue

		if average > slowest_time:
			slowest_time = average
			slowest_emotion = emotion

	return slowest_emotion
	
func get_slowest_size() -> CreatureData.CreatureSize:

	var slowest_size := CreatureData.CreatureSize.SMALL
	var slowest_time := -1.0

	for size in size_stats.keys():

		var average: float = size_stats[size].get_average_reaction_time()

		if average <= 0.0:
			continue

		if average > slowest_time:
			slowest_time = average
			slowest_size = size

	return slowest_size
	
func get_emotion_average_time(
	emotion: CreatureData.CreatureEmotion
) -> float:

	if not emotion_stats.has(emotion):
		return 0.0

	return emotion_stats[emotion].get_average_reaction_time()
	
func get_size_average_time(
	size: CreatureData.CreatureSize
) -> float:

	if not size_stats.has(size):
		return 0.0

	return size_stats[size].get_average_reaction_time()
