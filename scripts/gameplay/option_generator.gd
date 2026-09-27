extends Node
class_name OptionGenerator


var options_container: GridContainer

var options: Array[OptionCreature] = []

var correct_index: int = -1

var last_round_data: Array[CreatureData] = []
var last_correct_index: int = -1

var active_options_count: int = 1


# ============================================================
# SETUP
# ============================================================

func setup(container: GridContainer) -> void:
	if container == null:
		push_error("OptionGenerator: options_container es null.")
		return

	options_container = container

	_register_options()


# ============================================================
# REGISTRO
# ============================================================

func _register_options() -> void:
	options.clear()

	if options_container == null:
		push_error("OptionGenerator: no existe options_container.")
		return

	for cell in options_container.get_children():

		var option := _find_option_creature(cell)

		if option != null:
			options.append(option)

	print(
		"OptionCreature registradas: ",
		options.size()
	)

	_update_option_visibility()


func _find_option_creature(node: Node) -> OptionCreature:

	if node is OptionCreature:
		return node as OptionCreature

	for child in node.get_children():

		var result := _find_option_creature(child)

		if result != null:
			return result

	return null


# ============================================================
# OBTENER OPTION CARD
# ============================================================

func _get_option_card(index: int) -> OptionCard:

	if index < 0 or index >= options.size():
		return null

	var creature := options[index]

	if creature == null:
		return null

	var node: Node = creature

	while node != null:

		if node is OptionCard:
			return node as OptionCard

		node = node.get_parent()

	return null


# ============================================================
# VISIBILIDAD
# ============================================================

func _update_option_visibility() -> void:

	for index in range(options.size()):

		var card := _get_option_card(index)

		if card == null:
			push_warning(
				"OptionGenerator: no se encontró OptionCard para index %d."
				% index
			)

			continue

		var is_active := index < active_options_count

		card.set_active(is_active)


# ============================================================
# ÍNDICES ACTIVOS
# ============================================================

func _get_active_option_indices() -> Array[int]:

	var active_indices: Array[int] = []

	for index in range(options.size()):

		if index >= active_options_count:
			break

		if options[index] == null:
			continue

		active_indices.append(index)

	return active_indices


# ============================================================
# GENERACIÓN PRINCIPAL
# ============================================================

func generate_from_request(
	request: RuleRequest,
	hints: GenerationHints = null
) -> RuleResult:

	if request == null:

		push_warning("RuleRequest nulo.")

		return RuleResult.new(
			"Petición inválida.",
			-1
		)

	if options.is_empty():

		push_warning(
			"No hay OptionCreature registradas."
		)

		return RuleResult.new(
			"No hay opciones disponibles.",
			-1
		)

	# --------------------------------------------------------
	# REPETIR RONDA ANTERIOR
	# --------------------------------------------------------

	if (
		hints != null
		and hints.repeat_previous_layout
		and not last_round_data.is_empty()
	):

		_restore_previous_round()

		return RuleResult.new(
			request.instruction,
			last_correct_index
		)

	# --------------------------------------------------------
	# ASEGURAR VISIBILIDAD
	# --------------------------------------------------------

	_update_option_visibility()

	var active_indices := _get_active_option_indices()

	if active_indices.is_empty():

		push_error(
			"OptionGenerator: no existen opciones activas."
		)

		return RuleResult.new(
			"No hay opciones activas.",
			-1
		)

	# --------------------------------------------------------
	# ELEGIR CORRECTA
	# --------------------------------------------------------

	correct_index = _get_correct_index(
		hints,
		active_indices
	)

	if correct_index == -1:

		push_error(
			"OptionGenerator: correct_index inválido."
		)

		return RuleResult.new(
			"Error generando opciones.",
			-1
		)

	# --------------------------------------------------------
	# GENERAR REGLA
	# --------------------------------------------------------

	match request.rule_type:

		RuleRequest.RuleType.COLOR:
			_generate_color(request)

		RuleRequest.RuleType.EMOTION:
			_generate_emotion(request)

		RuleRequest.RuleType.SIZE:
			_generate_size(request)
			
		RuleRequest.RuleType.SHAPE:
			_generate_shape(request)

		RuleRequest.RuleType.COLOR_EMOTION:
			_generate_color_emotion(request)

		RuleRequest.RuleType.COLOR_SIZE:
			_generate_color_size(request)

		RuleRequest.RuleType.EMOTION_SIZE:
			_generate_emotion_size(request)

		RuleRequest.RuleType.COLOR_EMOTION_SIZE:
			_generate_color_emotion_size(request)

		_:
			push_warning(
				"Tipo de regla no soportado: %s"
				% request.rule_type
			)

			correct_index = -1

	_save_current_round()

	print(
		"Ronda generada | correcta: ",
		correct_index,
		" | activas: ",
		active_options_count,
		" | total: ",
		options.size()
	)

	return RuleResult.new(
		request.instruction,
		correct_index
	)


# ============================================================
# CORRECT INDEX
# ============================================================

func _get_correct_index(
	hints: GenerationHints,
	active_indices: Array[int]
) -> int:

	if active_indices.is_empty():
		return -1

	if (
		hints != null
		and hints.has_preferred_position()
	):

		var preferred_position := clampi(
			hints.preferred_correct_position,
			0,
			active_indices.size() - 1
		)

		return active_indices[preferred_position]

	return active_indices.pick_random()


# ============================================================
# COLOR
# ============================================================

func _generate_color(request: RuleRequest) -> void:

	var available_colors := _get_shuffled_colors_except(
		request.target_color
	)

	var distractor_index := 0

	for index in range(active_options_count):

		var creature := options[index]
		var data := CreatureData.new()

		if request.inverted:

			if index == correct_index:
				data.color = available_colors.pick_random()
			else:
				data.color = request.target_color

		else:

			if index == correct_index:

				data.color = request.target_color

			else:

				if distractor_index >= available_colors.size():

					distractor_index = 0
					available_colors.shuffle()

				data.color = available_colors[distractor_index]
				distractor_index += 1

		data.emotion = _get_random_emotion()
		data.size = CreatureData.CreatureSize.MEDIUM

		creature.set_data(data)


# ============================================================
# EMOTION
# ============================================================

func _generate_emotion(request: RuleRequest) -> void:

	var available_emotions := _get_shuffled_emotions_except(
		request.target_emotion
	)

	var distractor_index := 0

	for index in range(active_options_count):

		var creature := options[index]
		var data := CreatureData.new()

		data.color = _get_random_color()

		if request.inverted:

			if index == correct_index:
				data.emotion = available_emotions.pick_random()
			else:
				data.emotion = request.target_emotion

		else:

			if index == correct_index:

				data.emotion = request.target_emotion

			else:

				if distractor_index >= available_emotions.size():

					distractor_index = 0
					available_emotions.shuffle()

				data.emotion = available_emotions[distractor_index]
				distractor_index += 1

		data.size = CreatureData.CreatureSize.MEDIUM

		creature.set_data(data)


# ============================================================
# SIZE
# ============================================================

func _generate_size(request: RuleRequest) -> void:

	var available_sizes := _get_shuffled_sizes_except(
		request.target_size
	)

	var distractor_index := 0

	for index in range(active_options_count):

		var creature := options[index]
		var data := CreatureData.new()

		data.color = _get_random_color()
		data.emotion = _get_random_emotion()

		if request.inverted:

			if index == correct_index:
				data.size = available_sizes.pick_random()
			else:
				data.size = request.target_size

		else:

			if index == correct_index:

				data.size = request.target_size

			else:

				if distractor_index >= available_sizes.size():

					distractor_index = 0
					available_sizes.shuffle()

				data.size = available_sizes[distractor_index]
				distractor_index += 1

		creature.set_data(data)


# ============================================================
# SHAPE
# ============================================================

func _generate_shape(request: RuleRequest) -> void:

	var available_shapes := _get_shuffled_shapes_except(
		request.target_shape
	)

	var distractor_index := 0

	for index in range(active_options_count):

		var creature := options[index]
		var data := CreatureData.new()

		data.color = _get_random_color()
		data.emotion = _get_random_emotion()
		data.size = CreatureData.CreatureSize.MEDIUM

		if request.inverted:

			if index == correct_index:
				data.shape = available_shapes.pick_random()
			else:
				data.shape = request.target_shape

		else:

			if index == correct_index:

				data.shape = request.target_shape

			else:

				if distractor_index >= available_shapes.size():

					distractor_index = 0
					available_shapes.shuffle()

				data.shape = available_shapes[distractor_index]
				distractor_index += 1

		creature.set_data(data)

# ============================================================
# COLOR + EMOTION
# ============================================================

func _generate_color_emotion(request: RuleRequest) -> void:

	var available_colors := _get_shuffled_colors_except(
		request.target_color
	)

	var available_emotions := _get_shuffled_emotions_except(
		request.target_emotion
	)

	var color_index := 0
	var emotion_index := 0

	for index in range(active_options_count):

		var creature := options[index]
		var data := CreatureData.new()

		if index == correct_index:

			data.color = request.target_color
			data.emotion = request.target_emotion

		else:

			var distractor_type := randi_range(0, 2)

			match distractor_type:

				0:

					data.color = request.target_color

					if emotion_index >= available_emotions.size():

						emotion_index = 0
						available_emotions.shuffle()

					data.emotion = available_emotions[emotion_index]
					emotion_index += 1

				1:

					if color_index >= available_colors.size():

						color_index = 0
						available_colors.shuffle()

					data.color = available_colors[color_index]
					color_index += 1

					data.emotion = request.target_emotion

				2:

					if color_index >= available_colors.size():

						color_index = 0
						available_colors.shuffle()

					if emotion_index >= available_emotions.size():

						emotion_index = 0
						available_emotions.shuffle()

					data.color = available_colors[color_index]
					color_index += 1

					data.emotion = available_emotions[emotion_index]
					emotion_index += 1

		data.size = CreatureData.CreatureSize.MEDIUM

		creature.set_data(data)


# ============================================================
# COLOR + SIZE
# ============================================================

func _generate_color_size(request: RuleRequest) -> void:

	var available_colors := _get_shuffled_colors_except(
		request.target_color
	)

	var available_sizes := _get_shuffled_sizes_except(
		request.target_size
	)

	var color_index := 0
	var size_index := 0
	var distractor_number := 0

	for index in range(active_options_count):

		var creature := options[index]
		var data := CreatureData.new()

		data.emotion = _get_random_emotion()

		if index == correct_index:

			data.color = request.target_color
			data.size = request.target_size

		else:

			var distractor_type := distractor_number % 3
			distractor_number += 1

			match distractor_type:

				0:

					data.color = request.target_color

					if size_index >= available_sizes.size():

						size_index = 0
						available_sizes.shuffle()

					data.size = available_sizes[size_index]
					size_index += 1

				1:

					if color_index >= available_colors.size():

						color_index = 0
						available_colors.shuffle()

					data.color = available_colors[color_index]
					color_index += 1

					data.size = request.target_size

				2:

					if color_index >= available_colors.size():

						color_index = 0
						available_colors.shuffle()

					if size_index >= available_sizes.size():

						size_index = 0
						available_sizes.shuffle()

					data.color = available_colors[color_index]
					color_index += 1

					data.size = available_sizes[size_index]
					size_index += 1

		creature.set_data(data)


# ============================================================
# EMOTION + SIZE
# ============================================================

func _generate_emotion_size(request: RuleRequest) -> void:

	var available_emotions := _get_shuffled_emotions_except(
		request.target_emotion
	)

	var available_sizes := _get_shuffled_sizes_except(
		request.target_size
	)

	var emotion_index := 0
	var size_index := 0
	var distractor_number := 0

	for index in range(active_options_count):

		var creature := options[index]
		var data := CreatureData.new()

		data.color = _get_random_color()

		if index == correct_index:

			data.emotion = request.target_emotion
			data.size = request.target_size

		else:

			var distractor_type := distractor_number % 3
			distractor_number += 1

			match distractor_type:

				0:

					data.emotion = request.target_emotion

					if size_index >= available_sizes.size():

						size_index = 0
						available_sizes.shuffle()

					data.size = available_sizes[size_index]
					size_index += 1

				1:

					if emotion_index >= available_emotions.size():

						emotion_index = 0
						available_emotions.shuffle()

					data.emotion = available_emotions[emotion_index]
					emotion_index += 1

					data.size = request.target_size

				2:

					if emotion_index >= available_emotions.size():

						emotion_index = 0
						available_emotions.shuffle()

					if size_index >= available_sizes.size():

						size_index = 0
						available_sizes.shuffle()

					data.emotion = available_emotions[emotion_index]
					emotion_index += 1

					data.size = available_sizes[size_index]
					size_index += 1

		creature.set_data(data)


# ============================================================
# COLOR + EMOTION + SIZE
# ============================================================

func _generate_color_emotion_size(
	request: RuleRequest
) -> void:

	var available_colors := _get_shuffled_colors_except(
		request.target_color
	)

	var available_emotions := _get_shuffled_emotions_except(
		request.target_emotion
	)

	var available_sizes := _get_shuffled_sizes_except(
		request.target_size
	)

	var color_index := 0
	var emotion_index := 0
	var size_index := 0
	var distractor_number := 0

	for index in range(active_options_count):

		var creature := options[index]
		var data := CreatureData.new()

		if index == correct_index:

			data.color = request.target_color
			data.emotion = request.target_emotion
			data.size = request.target_size

		else:

			var distractor_type := distractor_number % 6
			distractor_number += 1

			match distractor_type:

				0:
					# Solo tamaño incorrecto.

					data.color = request.target_color
					data.emotion = request.target_emotion

					data.size = _next_size(
						available_sizes,
						size_index
					)

					size_index += 1

				1:
					# Solo emoción incorrecta.

					data.color = request.target_color

					data.emotion = _next_emotion(
						available_emotions,
						emotion_index
					)

					emotion_index += 1

					data.size = request.target_size

				2:
					# Solo color incorrecto.

					data.color = _next_color(
						available_colors,
						color_index
					)

					color_index += 1

					data.emotion = request.target_emotion
					data.size = request.target_size

				3:
					# Color correcto.
					# Emoción y tamaño incorrectos.

					data.color = request.target_color

					data.emotion = _next_emotion(
						available_emotions,
						emotion_index
					)

					emotion_index += 1

					data.size = _next_size(
						available_sizes,
						size_index
					)

					size_index += 1

				4:
					# Emoción correcta.
					# Color y tamaño incorrectos.

					data.color = _next_color(
						available_colors,
						color_index
					)

					color_index += 1

					data.emotion = request.target_emotion

					data.size = _next_size(
						available_sizes,
						size_index
					)

					size_index += 1

				5:
					# Tamaño correcto.
					# Color y emoción incorrectos.

					data.color = _next_color(
						available_colors,
						color_index
					)

					color_index += 1

					data.emotion = _next_emotion(
						available_emotions,
						emotion_index
					)

					emotion_index += 1

					data.size = request.target_size

		creature.set_data(data)


# ============================================================
# AUXILIARES DE COLOR
# ============================================================

func _get_random_color() -> CreatureData.CreatureColor:
	return CreatureData.CreatureColor.values().pick_random()


func _get_random_color_except(
	excluded: CreatureData.CreatureColor
) -> CreatureData.CreatureColor:

	var colors: Array = CreatureData.CreatureColor.values().duplicate()

	colors.erase(excluded)

	return colors.pick_random() as CreatureData.CreatureColor


func _get_shuffled_colors_except(
	excluded: CreatureData.CreatureColor
) -> Array[CreatureData.CreatureColor]:

	var colors: Array[CreatureData.CreatureColor] = []

	for color in CreatureData.CreatureColor.values():

		if color != excluded:
			colors.append(color)

	colors.shuffle()

	return colors


# ============================================================
# AUXILIARES DE EMOCIÓN
# ============================================================

func _get_random_emotion() -> CreatureData.CreatureEmotion:
	return CreatureData.CreatureEmotion.values().pick_random()


func _get_random_emotion_except(
	excluded: CreatureData.CreatureEmotion
) -> CreatureData.CreatureEmotion:

	var emotions: Array = CreatureData.CreatureEmotion.values().duplicate()

	emotions.erase(excluded)

	return emotions.pick_random() as CreatureData.CreatureEmotion


func _get_shuffled_emotions_except(
	excluded: CreatureData.CreatureEmotion
) -> Array[CreatureData.CreatureEmotion]:

	var emotions: Array[CreatureData.CreatureEmotion] = []

	for emotion in CreatureData.CreatureEmotion.values():

		if emotion != excluded:
			emotions.append(emotion)

	emotions.shuffle()

	return emotions


# ============================================================
# AUXILIARES DE TAMAÑO
# ============================================================

func _get_random_size() -> CreatureData.CreatureSize:
	return CreatureData.CreatureSize.values().pick_random()


func _get_shuffled_sizes_except(
	excluded: CreatureData.CreatureSize
) -> Array[CreatureData.CreatureSize]:

	var sizes: Array[CreatureData.CreatureSize] = []

	for size in CreatureData.CreatureSize.values():

		if size != excluded:
			sizes.append(size)

	sizes.shuffle()

	return sizes


# ============================================================
# NEXT
# ============================================================

func _next_color(
	colors: Array[CreatureData.CreatureColor],
	index: int
) -> CreatureData.CreatureColor:

	if colors.is_empty():

		push_error("No hay colores alternativos.")

		return CreatureData.CreatureColor.RED

	return colors[index % colors.size()]


func _next_emotion(
	emotions: Array[CreatureData.CreatureEmotion],
	index: int
) -> CreatureData.CreatureEmotion:

	if emotions.is_empty():

		push_error("No hay emociones alternativas.")

		return CreatureData.CreatureEmotion.NEUTRAL

	return emotions[index % emotions.size()]


func _next_size(
	sizes: Array[CreatureData.CreatureSize],
	index: int
) -> CreatureData.CreatureSize:

	if sizes.is_empty():

		push_error("No hay tamaños alternativos.")

		return CreatureData.CreatureSize.MEDIUM

	return sizes[index % sizes.size()]


# ============================================================
# AUXILIARES DE FORMA
# ============================================================

func _get_random_shape() -> CreatureData.CreatureShape:
	return CreatureData.CreatureShape.values().pick_random()


func _get_random_shape_except(
	excluded: CreatureData.CreatureShape
) -> CreatureData.CreatureShape:

	var shapes: Array = (
		CreatureData.CreatureShape.values().duplicate()
	)

	shapes.erase(excluded)

	return shapes.pick_random() as CreatureData.CreatureShape


func _get_shuffled_shapes_except(
	excluded: CreatureData.CreatureShape
) -> Array[CreatureData.CreatureShape]:

	var shapes: Array[CreatureData.CreatureShape] = []

	for shape in CreatureData.CreatureShape.values():
		if shape != excluded:
			shapes.append(shape)

	shapes.shuffle()

	return shapes


func _next_shape(
	shapes: Array[CreatureData.CreatureShape],
	index: int
) -> CreatureData.CreatureShape:

	if shapes.is_empty():
		push_error("No hay formas alternativas.")

		return CreatureData.CreatureShape.BUDDY

	return shapes[index % shapes.size()]


# ============================================================
# GUARDAR RONDA
# ============================================================

func _save_current_round() -> void:

	last_round_data.clear()

	for index in range(active_options_count):

		if index >= options.size():
			break

		var original := options[index].data

		if original == null:
			continue

		last_round_data.append(
			original.duplicate_data()
		)

	last_correct_index = correct_index


# ============================================================
# RESTAURAR RONDA
# ============================================================

func _restore_previous_round() -> void:

	for index in range(last_round_data.size()):

		if index >= options.size():
			break

		options[index].set_data(
			last_round_data[index].duplicate_data()
		)

	correct_index = last_correct_index

	_update_option_visibility()


# ============================================================
# DIFICULTAD
# ============================================================

func set_difficulty(difficulty: int) -> void:

	match difficulty:

		1, 2:
			active_options_count = 2

		3:
			active_options_count = 3

		4:
			active_options_count = 6

		_:
			active_options_count = 9

	active_options_count = mini(
		active_options_count,
		options.size()
	)

	_update_option_visibility()

	print(
		"Dificultad: ",
		difficulty,
		" | activas: ",
		active_options_count,
		" | total: ",
		options.size()
	)

func apply_online_round(
	options_data: Array,
) -> void:

	if options_data.is_empty():
		push_error(
			"OptionGenerator: ronda online sin opciones."
		)
		return

	active_options_count = mini(
		options_data.size(),
		options.size()
	)

	_update_option_visibility()

	for index in range(active_options_count):

		var raw_data = options_data[index]

		if typeof(raw_data) != TYPE_DICTIONARY:
			push_error(
				"OptionGenerator: opción online inválida."
			)
			continue

		var data := CreatureData.new()

		data.color = int(
			raw_data.get(
				"color",
				CreatureData.CreatureColor.BLUE
			)
		)

		data.emotion = int(
			raw_data.get(
				"emotion",
				CreatureData.CreatureEmotion.NEUTRAL
			)
		)

		data.size = int(
			raw_data.get(
				"size",
				CreatureData.CreatureSize.MEDIUM
			)
		)

		data.shape = int(
			raw_data.get(
				"shape",
				CreatureData.CreatureShape.BUDDY
			)
		)

		options[index].set_data(data)

	print(
		"Ronda online aplicada | correcta: ",
		correct_index,
		" | opciones: ",
		active_options_count
	)
