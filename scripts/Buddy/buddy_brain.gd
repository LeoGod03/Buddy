extends Node
class_name BuddyBrain


var dialogue: BuddyDialogue
var dialogue_database: BuddyDialogueDatabase

var hypothesis := PlayerHypothesis.new()
var memory := BuddyMemory.new()
var conversation_memory := BuddyConversationMemory.new()

var thought_generator := BuddyThoughtGenerator.new()
var thought_pool := BuddyThoughtPool.new()

var current_experiment: Experiment

var available_experiments: Array[Experiment] = []

var player_profile: PlayerProfile

const EXPERIMENT_COOLDOWN_ROUNDS := 3

var rounds_since_last_experiment: int = 0

const FAVORITE_POSITION_EXPERIMENT_CHANCE := 0.35
var favorite_position_confidence: float = 0.0

var knows_reaction_speed := false
var knows_favorite_position := false
var knows_color := false
var knows_size := false
var knows_emotion := false

func on_round_started(profile: PlayerProfile) -> void:
	thought_pool.advance_round()
	conversation_memory.advance_round()

	var new_thoughts := thought_generator.generate_start_thoughts(
		profile
	)

	if conversation_memory.has_discussed(
		BuddyDialogueKeys.INTRO
	):
		_remove_thought_by_key(
			new_thoughts,
			BuddyDialogueKeys.INTRO
		)

	thought_pool.add_all(new_thoughts)

	_try_to_speak()

func setup(
	dialogue_reference: BuddyDialogue,
	database_reference: BuddyDialogueDatabase,
	player_profile_reference: PlayerProfile
) -> void:
	dialogue = dialogue_reference
	dialogue_database = database_reference
	player_profile = player_profile_reference
	dialogue.show_text(tr("buddy.intro.1"))

func _remove_thought_by_key(
	thoughts: Array[BuddyThought],
	key: StringName
) -> void:
	for index in range(
		thoughts.size() - 1,
		-1,
		-1
	):
		if thoughts[index].key == key:
			thoughts.remove_at(index)

func on_round_finished(
	profile: PlayerProfile,
	is_correct: bool,
	reaction_time: float
) -> void:
	hypothesis.update_after_round(
		is_correct,
		reaction_time
	)

	var new_thoughts := thought_generator.generate_finish_thoughts(
		profile,
		hypothesis,
		memory,
		is_correct,
		reaction_time
	)

	thought_pool.add_all(new_thoughts)

	_try_to_speak()


func _try_to_speak() -> void:
	_print_thought_pool()

	var excluded_keys := _get_recently_used_keys()

	print(
		"Temas excluidos: ",
		excluded_keys
	)

	var selected_thought := thought_pool.pick_best(
		excluded_keys
	)

	if selected_thought == null:
		print(
			"No hay pensamientos nuevos. Buddy intentará repetir uno reciente."
		)

		selected_thought = thought_pool.pick_best([])

	if selected_thought == null:
		print("Buddy no encontró ningún pensamiento en el pool.")
		return

	print(
		"Buddy eligió: ",
		selected_thought.key,
		" | prioridad: ",
		selected_thought.priority,
		" | rondas restantes: ",
		selected_thought.remaining_rounds
	)

	var text := dialogue_database.get_random(
		String(selected_thought.key)
	)

	if text.is_empty():
		push_warning(
			"No se encontró diálogo para: %s"
			% selected_thought.key
		)
		return

	dialogue.show_text(text)

	conversation_memory.register_topic(
		selected_thought.key
	)

	_apply_spoken_thought_effect(
		selected_thought
	)

	thought_pool.remove(selected_thought)

	print("Buddy dijo: ", text)

func _print_thought_pool() -> void:
	print("")
	print("===== PENSAMIENTOS DE BUDDY =====")

	if thought_pool.thoughts.is_empty():
		print("El pool está vacío.")
		print("===============================")
		return

	for thought in thought_pool.thoughts:
		print(
			thought.key,
			" | prioridad: ",
			thought.priority,
			" | duración: ",
			thought.remaining_rounds
		)

	print("===============================")

func _get_recently_used_keys() -> Array[StringName]:
	var excluded_keys: Array[StringName] = []

	for thought in thought_pool.thoughts:
		if conversation_memory.was_used_recently(
			thought.key
		):
			excluded_keys.append(thought.key)

	return excluded_keys


func _apply_spoken_thought_effect(
	thought: BuddyThought
) -> void:
	match thought.key:
		BuddyDialogueKeys.HYPOTHESIS_IMPULSIVE, \
		BuddyDialogueKeys.HYPOTHESIS_ANALYTICAL:
			memory.has_announced_trait = true
			memory.last_confidence = hypothesis.get_confidence()

		BuddyDialogueKeys.CERTAINTY_IMPULSIVE, \
		BuddyDialogueKeys.CERTAINTY_ANALYTICAL:
			memory.rounds_since_change = 0
			memory.last_confidence = hypothesis.get_confidence()

func choose_next_experiment() -> Experiment:

	if !knows_reaction_speed:
		current_experiment = ReactionSpeedExperiment.new()
		return current_experiment

	if !knows_favorite_position:
		current_experiment = FavoritePositionExperiment.new(
			player_profile.get_favorite_position()
		)
		return current_experiment

	if !knows_color:
		current_experiment = ColorPreferenceExperiment.new(
			player_profile.get_slowest_color()
		)
		return current_experiment

	current_experiment = NoExperiment.new()

	return current_experiment
	
func evaluate_current_experiment(
	selected_index: int,
	correct_index: int,
	reaction_time: float
) -> bool:

	if current_experiment == null:
		return false

	if current_experiment is NoExperiment:
		current_experiment = null
		return false

	var experiment := current_experiment
	current_experiment = null

	var confirmed := false

	if experiment is ReactionSpeedExperiment:

		confirmed = experiment.evaluate_reaction_time(
			reaction_time
		)

	elif experiment is ColorPreferenceExperiment:

		confirmed = experiment.evaluate_color(
			player_profile
		)

	else:

		confirmed = experiment.evaluate(
			selected_index,
			correct_index
		)

	if confirmed:

		if experiment is ReactionSpeedExperiment:
			knows_reaction_speed = true

		elif experiment is FavoritePositionExperiment:
			knows_favorite_position = true

		elif experiment is ColorPreferenceExperiment:
			knows_color = true

	if experiment is FavoritePositionExperiment:

		_update_favorite_position_confidence(
			confirmed
		)

		_speak_about_favorite_position_experiment(
			confirmed
		)

	print(
		"Experimento: ",
		experiment.description,
		" | Confirmado: ",
		confirmed
	)

	return confirmed
	
func _update_favorite_position_confidence(
	confirmed: bool
) -> void:
	if confirmed:
		favorite_position_confidence += 1.0
	else:
		favorite_position_confidence -= 1.0

	favorite_position_confidence = clampf(
		favorite_position_confidence,
		0.0,
		5.0
	)
	
func _speak_about_favorite_position_experiment(
	confirmed: bool
) -> void:
	if dialogue == null:
		return

	if confirmed:
		if favorite_position_confidence >= 4.0:
			dialogue.show_text(
				"Ya sabía que volverías ahí."
			)
		elif favorite_position_confidence >= 2.0:
			dialogue.show_text(
				"Sigues eligiendo esa zona..."
			)
		else:
			dialogue.show_text(
				"Interesante elección."
			)
	else:
		if favorite_position_confidence <= 1.0:
			dialogue.show_text(
				"Tal vez me equivoqué contigo."
			)
		else:
			dialogue.show_text(
				"Esta vez cambiaste de idea."
			)

func get_debug_info() -> Dictionary:
	var experiment_name := "Ninguno"

	if current_experiment != null:
		experiment_name = current_experiment.description

	var favorite := "Desconocida"

	if (
		player_profile != null
		and player_profile.has_clear_favorite_position()
	):
		favorite = str(
			player_profile.get_favorite_position()
		)

	return {
		"experiment": experiment_name,
		"favorite": favorite,
		"confidence": favorite_position_confidence,
		"last_result": ""
	}

func generate_summary() -> String:
	var lines: Array[String] = []

	lines.append(_summary_reaction_speed())
	lines.append(_summary_position())
	lines.append(_summary_color())
	lines.append(_summary_general())

	return "\n\n".join(lines)


func generate_summary_keys() -> Array[String]:
	var keys: Array[String] = []

	keys.append(_summary_reaction_speed_key())
	keys.append(_summary_position_key())
	keys.append(_summary_color_key())
	keys.append(_summary_general_key())

	return keys

func _summary_reaction_speed() -> String:

	var average := player_profile.get_average_reaction_time()

	if average <= 0.0:
		return tr("buddy.summary.reaction.no_data")

	if average < 0.45:
		return tr("buddy.summary.reaction.very_fast")

	if average < 1.0:
		return tr("buddy.summary.reaction.fast")

	return tr("buddy.summary.reaction.thoughtful")

func _summary_reaction_speed_key() -> String:

	var average := player_profile.get_average_reaction_time()

	if average <= 0.0:
		return "buddy.summary.reaction.no_data"

	if average < 0.45:
		return "buddy.summary.reaction.very_fast"

	if average < 1.0:
		return "buddy.summary.reaction.fast"

	return "buddy.summary.reaction.thoughtful"

func _summary_position() -> String:

	if !player_profile.has_clear_favorite_position():
		return tr("buddy.summary.position.none")

	match player_profile.get_favorite_position():

		0:
			return tr("buddy.summary.position.top_left")

		1:
			return tr("buddy.summary.position.top_right")

		2:
			return tr("buddy.summary.position.bottom_left")

		3:
			return tr("buddy.summary.position.bottom_right")

	return ""

func _summary_position_key() -> String:

	if !player_profile.has_clear_favorite_position():
		return "buddy.summary.position.none"

	match player_profile.get_favorite_position():

		0:
			return "buddy.summary.position.top_left"

		1:
			return "buddy.summary.position.top_right"

		2:
			return "buddy.summary.position.bottom_left"

		3:
			return "buddy.summary.position.bottom_right"

	return "buddy.summary.position.none"

func _summary_color() -> String:

	var color := player_profile.get_slowest_color()

	match color:

		CreatureData.CreatureColor.RED:
			return tr("buddy.summary.color.red")

		CreatureData.CreatureColor.BLUE:
			return tr("buddy.summary.color.blue")

		CreatureData.CreatureColor.GREEN:
			return tr("buddy.summary.color.green")

		CreatureData.CreatureColor.YELLOW:
			return tr("buddy.summary.color.yellow")

		CreatureData.CreatureColor.PURPLE:
			return tr("buddy.summary.color.purple")

	return tr("buddy.summary.color.none")

func _summary_color_key() -> String:

	var color := player_profile.get_slowest_color()

	match color:

		CreatureData.CreatureColor.RED:
			return "buddy.summary.color.red"

		CreatureData.CreatureColor.BLUE:
			return "buddy.summary.color.blue"

		CreatureData.CreatureColor.GREEN:
			return "buddy.summary.color.green"

		CreatureData.CreatureColor.YELLOW:
			return "buddy.summary.color.yellow"

		CreatureData.CreatureColor.PURPLE:
			return "buddy.summary.color.purple"

	return "buddy.summary.color.none"

func _summary_general() -> String:

	var games := SaveGame.games_played

	if games < 5:
		return tr("buddy.summary.general.beginning")

	if games < 20:
		return tr("buddy.summary.general.learning")

	return tr("buddy.summary.general.familiar")

func _summary_general_key() -> String:

	var games := SaveGame.games_played

	if games < 5:
		return "buddy.summary.general.beginning"

	if games < 20:
		return "buddy.summary.general.learning"

	return "buddy.summary.general.familiar"
