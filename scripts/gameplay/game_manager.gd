extends Node
class_name GameManager

@export var streak_sound: AudioStream

@onready var buddy: Buddy = %Buddy
@onready var challenge_manager: ChallengeManager = %ChallengeManager
@onready var options_container: GridContainer = %Options
@onready var hud: HUD = %HUD
@onready var option_generator: OptionGenerator = %OptionGenerator
@onready var player_profile: PlayerProfile = %PlayerProfile
@onready var buddy_brain: BuddyBrain = %BuddyBrain
@onready var score_display: ScoreDisplay = %ScorePanel
@onready var streak_display: StreakDisplay = %StreakPanel
@onready var buddy_dialogue: BuddyDialogue = %BuddyDialogue
@onready var buddy_dialogue_database: BuddyDialogueDatabase = %BuddyDialogueDatabase
@onready var lives_display: LivesDisplay = %LivesDisplay
@onready var game_over_panel: GameOverPanel = %GameOverPanel
@onready var label_instruction: RichTextLabel = %InstructionLabel

@onready var instruction_sound: AudioStreamPlayer = %InstructionSound
@onready var correct_sound: AudioStreamPlayer = %CorrectSound
@onready var incorrect_sound: AudioStreamPlayer = %IncorrectSound
@onready var timeout_sound: AudioStreamPlayer = %TimeoutSound
@onready var tick_sound: AudioStreamPlayer = %TickSound

@onready var debug_panel: DebugPanel = %DebugPanel
@onready var failure_rule_panel: PanelContainer = %FailureRulePanel
@onready var failure_rule_label: RichTextLabel = %FailureRuleLabel

@export var online_mode: bool = false

@onready var round_results: Control = get_node_or_null("%RoundResults")
@onready var results_title: Label = get_node_or_null("%ResultsTitle")
@onready var results_list: VBoxContainer = get_node_or_null("%ResultsList")
@onready var results_status: Label = get_node_or_null("%ResultsStatus")

var current_online_round: int = 0
var current_challenge: Challenge
var options: Array[OptionCard] = []
var round_start_time: float = 0.0
var time_remaining: float = 0.0
var current_correct_index: int = -1
var current_time_limit: float = 0.0
var score: int = 0
var streak: int = 0
var last_tick_second: int = -1
var best_streak: int = 0
var best_score := 0
const MAX_LIVES: int = 3

var lives: int = MAX_LIVES
var game_over: bool = false

enum GameState {
	IDLE,
	WAITING_INPUT,
	REACTION
}
enum FailReason {
	WRONG_ANSWER,
	TIME_OUT
}


var game_state := GameState.IDLE
var current_request: RuleRequest

@onready var disconnect_overlay: Control = %DisconnectOverlay
@onready var disconnect_title: Label = %DisconnectTitle
@onready var disconnect_message: Label = %DisconnectMessage
@onready var disconnect_menu_button: Button = %DisconnectMenuButton

@onready var result_status: Label = %ResultStatus
@onready var result_points: Label = %ResultPoints
@onready var result_time: Label = %ResultTime
@onready var ranking_title: Label = %RankingTitle

func _ready() -> void:
	randomize()
	MusicManager.play_game()
	SaveGame.load_game()
	
	if !OnlineManager.online_round_started.is_connected(
		_on_online_round_started
	):
		OnlineManager.online_round_started.connect(
			_on_online_round_started
		)
		
	if not OnlineManager.match_results_received.is_connected(
		_on_online_match_results
	):
		OnlineManager.match_results_received.connect(
			_on_online_match_results
		)

	best_streak = SaveGame.best_streak
	best_score = SaveGame.best_score
	await get_tree().process_frame

	option_generator.setup(options_container)
	


	buddy_brain.setup(
		buddy_dialogue,
		buddy_dialogue_database,
		player_profile
	)

	game_over_panel.retry_requested.connect(
		_on_retry_requested
	)
	
	game_over_panel.menu_requested.connect(
		_on_menu_requested
	)

	_register_options()

	if online_mode:
		if not OnlineManager.server_message.is_connected(
			_on_online_server_message
		):
			OnlineManager.server_message.connect(
				_on_online_server_message
			)
			
		if not disconnect_menu_button.pressed.is_connected(
			_on_disconnect_menu_pressed
		):
			disconnect_menu_button.pressed.connect(
				_on_disconnect_menu_pressed
			)

		OnlineManager.send_game_loaded()
	else:
		start_game()

func _process(delta: float) -> void:
	debug_panel.update_data(
		buddy_brain.get_debug_info()
	)
	if game_state != GameState.WAITING_INPUT:
		return

	time_remaining -= delta
	time_remaining = maxf(time_remaining, 0.0)

	hud.show_timer(time_remaining)

	var displayed_second := ceili(time_remaining)

	if displayed_second <= 3 and displayed_second > 0:
		if displayed_second != last_tick_second:
			last_tick_second = displayed_second
			SoundManager.play(tick_sound)

	if time_remaining <= 0.0:
		if online_mode:
			time_remaining = 0.0
			hud.show_timer(0.0)
			game_state = GameState.REACTION
			return

		_on_time_over()

func _register_options() -> void:
	options.clear()

	for child in options_container.get_children():
		if child is not OptionCard:
			continue

		var card := child as OptionCard
		var creature := card.get_creature()

		if creature == null:
			push_error(
				"No se encontró la criatura de la tarjeta: %s" % card.name
			)
			continue

		options.append(card)

		if not creature.selected.is_connected(_on_option_selected):
			creature.selected.connect(_on_option_selected)

	print("Tarjetas registradas: ", options.size())

func start_game() -> void:
	lives = MAX_LIVES
	game_over = false
	score = 0
	streak = 0
	score_display.show_score(score)
	lives_display.update_lives(lives)
	streak_display.hide_streak()
	game_over_panel.hide_panel()
	game_state = GameState.WAITING_INPUT
	
	TrainDataManager.start_match(
		player_profile.nickname,
		player_profile.age_range,
		player_profile.sex,
		TranslationServer.get_locale()
	)

	start_round()

func start_round() -> void:
	var round_was_prepared := _prepare_round()

	if not round_was_prepared:
		return

	await _play_round_intro()
	_enable_player_input()

func _prepare_round() -> bool:
	game_state = GameState.REACTION
	
	var difficulty: int = (
		challenge_manager.get_current_difficulty(score)
	)
	option_generator.set_difficulty(difficulty)
	_update_grid_for_difficulty(difficulty)
	var current_rule: ChallengeRule = (
		challenge_manager.get_random_rule(difficulty)
	)

	if current_rule == null:
		push_error("No se encontró una regla para generar la ronda.")
		return false



	var request: RuleRequest = current_rule.create_request(
		difficulty
	)
	
	current_request = request
	
	print("==========================")
	print("Regla: ", current_rule.get_script().resource_path)
	print("Dificultad: ", difficulty)
	print("Instrucción: ", request.instruction)
	print("==========================")

	if request == null:
		push_error("La regla no pudo crear un RuleRequest.")
		return false
	
	
	print(
		"Score: ",
		score,
		" | Dificultad: ",
		difficulty
	)
	
	var generation_hints := GenerationHints.new()

	var experiment: Experiment = (
		buddy_brain.choose_next_experiment()
	)

	if experiment != null:
		experiment.apply(
			request,
			generation_hints
		)


	var result: RuleResult = (
		option_generator.generate_from_request(
			request,
			generation_hints
		)
	)
	
	print("DATOS TRAINING: ", _get_training_options())

	if result == null:
		push_error("OptionGenerator no pudo generar un RuleResult.")
		return false

	current_correct_index = result.correct_index
	current_time_limit = request.time_limit
	time_remaining = current_time_limit
	last_tick_second = ceili(time_remaining)

	hud.show_instruction(
		_format_instruction(request)
	)
	hud.show_timer(time_remaining)
	
	SoundManager.play(instruction_sound)
	VoiceManager.speak(result.instruction)
	buddy.play_round_start_expression()

	for card in options:
		card.show_normal()
		card.set_interactable(false)
		
	return true

func _record_training_round(
	selected_index: int,
	reaction_time: float,
	correct: bool
) -> void:
	
	if current_request == null:
		print(
			"GameManager: no se registra ronda; " +
			"no hay una ronda activa."
		)
		return

	var difficulty := challenge_manager.get_current_difficulty(score)
	var training_options := _get_training_options()
	var columns := options_container.columns
	var rows := ceili(
		float(training_options.size()) /
		float(columns)
	)
	
	var interruption := (
		TrainDataManager.get_round_interruption_data()
	)
	var round_data := {
		"round": TrainDataManager.current_match["rounds"].size() + 1,

		"difficulty": difficulty,

		"rule_type": current_request.rule_type,

		"instruction": current_request.instruction,

		"inverted": current_request.inverted,

		"time_limit": current_request.time_limit,

		"options_count": training_options.size(),
		
		"grid": {
			"columns": columns,
			"rows": rows
		},

		"options": training_options,

		"correct_index": current_correct_index,

		"selected_index": selected_index,

		"reaction_time": reaction_time,

		"correct": correct,
		
		"interruption": interruption,

		"player_state": {
			"score": score,
			"streak": streak,
			"lives": lives
		}
	}

	TrainDataManager.record_round(round_data)

func _get_training_options() -> Array:
	var training_options: Array = []

	for index in range(options.size()):
		var card: OptionCard = options[index]

		if not card.visible:
			continue

		var creature: OptionCreature = card.creature

		if creature == null:
			continue

		var creature_data := {
			"index": index,
			"color": CreatureData.CreatureColor.keys()[creature.color],
			"emotion": CreatureData.CreatureEmotion.keys()[creature.expression],
			"size": CreatureData.CreatureSize.keys()[creature.creature_size],
			"shape": CreatureData.CreatureShape.keys()[creature.shape]
		}

		training_options.append(creature_data)

	return training_options

func _play_round_intro() -> void:
	for i in range(options.size()):
		var card: OptionCard = options[i]
		card.play_intro(i * 0.05)

	await get_tree().create_timer(0.25).timeout

func _enable_player_input() -> void:
	round_start_time = Time.get_ticks_msec() / 1000.0
	game_state = GameState.WAITING_INPUT

	for card in options:
		card.set_interactable(true)

func _on_option_selected(
	creature: OptionCreature
) -> void:
		

	if game_over:
		return
		
	if game_state != GameState.WAITING_INPUT:
		return

	print(
		"GameManager recibió el clic de: ",
		creature.name
	)

	var selected_index := -1

	for index in range(options.size()):
		if options[index].get_creature() == creature:
			selected_index = index
			break

	if selected_index == -1:
		push_warning(
			"La criatura seleccionada no está registrada."
		)
		return


	# ==============================
	# MODO ONLINE
	# ==============================

	if online_mode:
		_on_online_option_selected(
			selected_index
		)
		return


	# ==============================
	# MODO INDIVIDUAL
	# ==============================

	if current_correct_index == -1:
		push_warning(
			"No se generó una opción correcta."
		)
		return

	var reaction_time := (
		Time.get_ticks_msec() / 1000.0
	) - round_start_time

	player_profile.register_position(
		selected_index
	)

	var is_correct := (
		selected_index ==
		current_correct_index
	)

	if current_request != null:

		match current_request.rule_type:

			RuleRequest.RuleType.COLOR:
				player_profile.register_color_attempt(
					current_request.target_color,
					reaction_time,
					is_correct
				)

			RuleRequest.RuleType.EMOTION:
				player_profile.register_emotion_attempt(
					current_request.target_emotion,
					reaction_time,
					is_correct
				)

			RuleRequest.RuleType.SIZE:
				player_profile.register_size_attempt(
					current_request.target_size,
					reaction_time,
					is_correct
				)

			RuleRequest.RuleType.COLOR_EMOTION:
				player_profile.register_color_attempt(
					current_request.target_color,
					reaction_time,
					is_correct
				)

				player_profile.register_emotion_attempt(
					current_request.target_emotion,
					reaction_time,
					is_correct
				)

			RuleRequest.RuleType.COLOR_SIZE:
				player_profile.register_color_attempt(
					current_request.target_color,
					reaction_time,
					is_correct
				)

				player_profile.register_size_attempt(
					current_request.target_size,
					reaction_time,
					is_correct
				)

			RuleRequest.RuleType.EMOTION_SIZE:
				player_profile.register_emotion_attempt(
					current_request.target_emotion,
					reaction_time,
					is_correct
				)

				player_profile.register_size_attempt(
					current_request.target_size,
					reaction_time,
					is_correct
				)

			RuleRequest.RuleType.COLOR_EMOTION_SIZE:
				player_profile.register_color_attempt(
					current_request.target_color,
					reaction_time,
					is_correct
				)

				player_profile.register_emotion_attempt(
					current_request.target_emotion,
					reaction_time,
					is_correct
				)

				player_profile.register_size_attempt(
					current_request.target_size,
					reaction_time,
					is_correct
				)
				
	_record_training_round(
		selected_index,
		reaction_time,
		is_correct
	)

	buddy_brain.evaluate_current_experiment(
		selected_index,
		current_correct_index,
		reaction_time
	)

	if not is_correct:
		await _fail_round(
			FailReason.WRONG_ANSWER,
			reaction_time,
			selected_index
		)
		return

	_resolve_correct_answer(
		selected_index,
		reaction_time
	)
	
func _end_game() -> void:
	game_over = true
	game_state = GameState.REACTION

	for card in options:
		card.set_interactable(false)

	# -------- Guardado --------

	SaveGame.games_played += 1

	if score > SaveGame.best_score:
		SaveGame.best_score = score

	if best_streak > SaveGame.best_streak:
		SaveGame.best_streak = best_streak
	
	SaveGame.last_buddy_analysis_keys = buddy_brain.generate_summary_keys()
	SaveGame.save_game()

	# --------------------------
	_hide_failure_rule()
	game_over_panel.show_results(
		score,
		best_streak
	)

	print("GAME OVER")
	print("Puntuación final: ", score)
	print("Mejor racha: ", best_streak)
	
	
	TrainDataManager.end_match(
		"game_over"
	)


func _next_round() -> void:
	await get_tree().create_timer(0.6).timeout
	start_round()
	
func _on_time_over() -> void:
	_fail_round(
		FailReason.TIME_OUT,
		current_time_limit
	)
	
func _on_retry_requested() -> void:
	start_game()

func _fail_round(
	reason: FailReason,
	reaction_time: float,
	selected_index: int = -1
) -> void:
	if game_over:
		return

	if game_state != GameState.WAITING_INPUT:
		return

	game_state = GameState.REACTION

	var broken_streak := streak

	streak = 0
	streak_display.hide_streak()

	lives -= 1
	lives_display.update_lives(lives)

	print("Vidas restantes: ", lives)

	for card in options:
		card.set_interactable(false)

	for index in range(options.size()):
		if index == current_correct_index:
			options[index].show_correct()
		elif index == selected_index:
			options[index].show_incorrect()
	
	_show_failure_rule()
	
	player_profile.register_reaction_time(reaction_time)
	

	match reason:
		FailReason.WRONG_ANSWER:
			SoundManager.play(incorrect_sound)

		FailReason.TIME_OUT:
			SoundManager.play(timeout_sound)
			time_remaining = 0.0
			hud.show_timer(0.0)
			
			_record_training_round(
				-1,
				reaction_time,
				false
			)
	
	_play_streak_break_sound()
	_explain_failed_round(reason)

	await get_tree().create_timer(1.5).timeout


	buddy_brain.on_round_finished(
		player_profile,
		false,
		reaction_time
	)

	if broken_streak >= 3:
		buddy.play_expression(&"angry", 1.1)

	elif reason == FailReason.WRONG_ANSWER:
		buddy.react_to_wrong_answer(
			reaction_time,
			current_time_limit
		)

	else:
		buddy.play_fail()

	if lives <= 0:
		_end_game()
		return
	
	_hide_failure_rule()
	_next_round()
	
	
func _resolve_correct_answer(
	selected_index: int,
	reaction_time: float
) -> void:
	if game_over:
		return

	if game_state != GameState.WAITING_INPUT:
		return

	game_state = GameState.REACTION

	for card in options:
		card.set_interactable(false)

	player_profile.register_reaction_time(
		reaction_time
	)

	

	streak += 1
	_play_streak_sound(streak)

	best_streak = maxi(
		best_streak,
		streak
	)

	var points_added := 1
	score += points_added

	score_display.show_score(
		score,
		points_added
	)

	streak_display.show_streak(streak)

	if streak >= 3:
		buddy.play_laugh()
	else:
		buddy.play_happy()

	for index in range(options.size()):
		if index == current_correct_index:
			options[index].show_correct()

	await get_tree().create_timer(0.4).timeout

	buddy_brain.on_round_finished(
		player_profile,
		true,
		reaction_time
	)

	if game_over:
		return

	_next_round()

func _on_menu_requested() -> void:

	get_tree().change_scene_to_file(
		"res://scenes/main.tscn"
	)

func _update_grid_for_difficulty(difficulty: int) -> void:
	var columns: int
	var rows: int
	var required_options: int

	if difficulty < 4:
		columns = mini(difficulty, 3)
		rows = ceili(float(difficulty) / 3.0)
		required_options = columns * rows
	else:
		# Dificultad 4+:
		# Grid aleatorio entre 2x2 y 3x3.
		columns = randi_range(2, 3)
		rows = randi_range(1, 3)

		# Cantidad aleatoria de criaturas, sin superar
		# la capacidad máxima del grid.
		var max_options := columns * rows

		required_options = randi_range(2, max_options)
		required_options = mini(required_options, options.size())
	
	option_generator.active_options_count = required_options
	
	options_container.columns = columns

	for index in range(options.size()):
		var card := options[index]

		if index < required_options:
			card.show()
		else:
			card.hide()

	print(
		"Grid: ",
		columns,
		" columnas x ",
		rows,
		" filas = ",
		required_options,
		" criaturas"
	)

func _explain_failed_round(reason: FailReason) -> void:
	if current_request == null:
		return

	if reason == FailReason.TIME_OUT:
		buddy_dialogue.show_text(
			"¡Se acabó el tiempo!\n" +
			current_request.instruction
		)
	else:
		buddy_dialogue.show_text(
			"¡Te equivocaste!\n" +
			current_request.instruction
		)
		
		
func _play_streak_sound(current_streak: int) -> void:
	if !SaveGame.sound_enabled:
		return
	
	if streak_sound == null:
		return

	var player := AudioStreamPlayer.new()
	player.stream = streak_sound

	var pitch := 1.0 + minf(
		float(current_streak - 1) * 0.08,
		0.8
	)

	player.pitch_scale = pitch

	add_child(player)
	player.play()

	player.finished.connect(
		player.queue_free
	)
	
func _play_streak_break_sound() -> void:
	
	if !SaveGame.sound_enabled:
		return
	if streak_sound == null:
		return

	var player := AudioStreamPlayer.new()
	player.stream = streak_sound
	player.pitch_scale = 0.65

	add_child(player)
	player.play()

	player.finished.connect(
		player.queue_free
	)
	
	
func _show_failure_rule() -> void:
	if current_request == null:
		return

	failure_rule_label.text = _format_instruction(
		current_request
	)

	failure_rule_panel.show()

	failure_rule_label.pivot_offset = (
		failure_rule_label.size / 2.0
	)

	failure_rule_label.scale = Vector2(0.75, 0.75)
	failure_rule_label.modulate.a = 0.0

	var tween := create_tween()
	tween.set_parallel(true)

	tween.tween_property(
		failure_rule_label,
		"scale",
		Vector2.ONE,
		0.25
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)

	tween.tween_property(
		failure_rule_label,
		"modulate:a",
		1.0,
		0.12
	)

	if current_request.inverted:
		await tween.finished
		_punch_failure_rule()

func _punch_failure_rule() -> void:
	var tween := create_tween()

	tween.tween_property(
		failure_rule_label,
		"scale",
		Vector2(1.08, 1.08),
		0.08
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)

	tween.tween_property(
		failure_rule_label,
		"scale",
		Vector2.ONE,
		0.12
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)

func _hide_failure_rule() -> void:
	if failure_rule_panel == null:
		return

	failure_rule_panel.hide()
	failure_rule_label.scale = Vector2.ONE
	failure_rule_label.modulate.a = 1.0
	

func _format_instruction(request: RuleRequest) -> String:
	if request == null:
		return ""

	var instruction := request.instruction
	
	
	
	if request.inverted:
		instruction = instruction.replace(
			"Do not",
			"[color=#FF4057][font_size=58][b]DO NOT[/b][/font_size][/color] "
		)
		
		instruction = instruction.replace(
			"No ",
			"[color=#FF4057][font_size=58][b]NO[/b][/font_size][/color] "
		)
		

	return instruction

func _on_online_round_started(
	data: Dictionary
) -> void:
	var options_data = data.get(
		"options",
		[]
	)

	option_generator.apply_online_round(
		options_data
	)

	var instruction := str(
		data.get(
			"instruction",
			""
		)
	)

	hud.show_instruction(
		instruction
	)

	var time_limit := float(
		data.get(
			"time_limit",
			5.0
		)
	)

	hud.show_timer(
		time_limit
	)

	print(
		"GameManager: Ronda online aplicada."
	)

func _on_online_server_message(data: Dictionary) -> void:

	if !online_mode:
		return

	var message_type := str(
		data.get("type", "")
	)
	
	print(
		"===== ONLINE EVENT ===== ",
		message_type,
		" | round: ",
		data.get("round", "-"),
		" | time: ",
		Time.get_ticks_msec()
	)

	match message_type:

		"ROUND_START":
			_start_online_round(data)

		"ANSWER_RESULT":
			_handle_online_answer_result(data)
			
		"ROUND_RESULTS":
			_handle_online_round_results(data)
			
		"ANSWER_TIMEOUT":
			_handle_online_answer_timeout(data)
			
		"MATCH_CANCELLED":
			_handle_online_match_cancelled(data)
			
func _start_online_round(data: Dictionary) -> void:
	
	print(
		">>>>> START ROUND ",
		data.get("round", 0),
		" | time: ",
		Time.get_ticks_msec()
	)
	current_online_round = int(
		data.get("round", 0)
	)

	var options_data: Array = data.get(
		"options",
		[]
	)

	if options_data.is_empty():
		push_error(
			"GameManager: ROUND_START sin opciones."
		)
		return

	option_generator.apply_online_round(
		options_data
	)

	var instruction := str(
		data.get("instruction", "")
	)

	var time_limit := float(
		data.get("time_limit", 5.0)
	)
	
	var grid: Dictionary = data.get(
		"grid",
		{}
	)

	var columns := int(
		grid.get(
			"columns",
			1
		)
	)

	options_container.columns = columns

	hud.show_instruction(
		instruction
	)

	time_remaining = time_limit

	hud.show_timer(
		time_remaining
	)

	last_tick_second = -1


	if round_results != null:
		round_results.hide()

	for card in options:
		card.show_normal()

	round_start_time = (
		Time.get_ticks_msec() / 1000.0
	)

	_enable_player_input()
	
func _on_online_option_selected(
	selected_index: int
) -> void:

	if game_state != GameState.WAITING_INPUT:
		return

	# Bloqueamos inmediatamente más respuestas.
	game_state = GameState.REACTION

	OnlineManager.send_answer(
		current_online_round,
		selected_index
	)

	print(
		"GameManager: respuesta online enviada | ",
		selected_index
	)

func _handle_online_answer_result(
	data: Dictionary
) -> void:

	var selected_index := int(
		data.get("selected_index", -1)
	)

	var correct_index := int(
		data.get("correct_index", -1)
	)

	var correct := bool(
		data.get("correct", false)
	)

	var reaction_time := float(
		data.get("reaction_time", 0.0)
	)
	
	var points := int(
		data.get("points", 0)
	)

	var total_score := int(
		data.get("total_score", 0)
	)

	if selected_index < 0:
		return

	if selected_index >= options.size():
		return

	if correct_index < 0:
		return

	if correct_index >= options.size():
		return


	# Bloquear todas las cartas.
	for card in options:
		card.set_interactable(false)


	# Mostrar la respuesta correcta.
	options[correct_index].show_correct()


	# Si eligió incorrectamente,
	# mostrar también su selección.
	if !correct:
		options[selected_index].show_incorrect()
		
	score = total_score

	score_display.show_score(
		score,
		points
	)
	
	print(
		"Resultado online | correcto: ",
		correct,
		" | tiempo: ",
		reaction_time,
		" | puntos: ",
		points,
		" | total: ",
		total_score
	)

func _handle_online_round_results(
	data: Dictionary
) -> void:

	if round_results == null:
		return


	game_state = GameState.IDLE


	var round_number := int(
		data.get(
			"round",
			0
		)
	)


	var ranking: Array = data.get(
		"ranking",
		[]
	)


	results_title.text = (
		"RESULTADOS - RONDA %d"
		% round_number
	)


	ranking_title.text = (
		"CLASIFICACIÓN"
	)


	# ========================================================
	# LIMPIAR RESULTADOS ANTERIORES
	# ========================================================

	for child in results_list.get_children():
		child.queue_free()


	# ========================================================
	# BUSCAR NUESTRO RESULTADO
	# ========================================================

	var my_result: Dictionary = {}


	for raw_player_data in ranking:

		if typeof(raw_player_data) != TYPE_DICTIONARY:
			continue


		var player_data: Dictionary = (
			raw_player_data
		)


		var player_id := str(
			player_data.get(
				"player_id",
				""
			)
		)


		if player_id == SaveGame.player_id:

			my_result = player_data

			break


	# ========================================================
	# MOSTRAR NUESTRO RESULTADO
	# ========================================================

	if not my_result.is_empty():

		var correct := bool(
			my_result.get(
				"correct",
				false
			)
		)


		var points := int(
			my_result.get(
				"points",
				0
			)
		)


		var reaction_time := float(
			my_result.get(
				"reaction_time",
				0.0
			)
		)


		if correct:

			result_status.text = (
				"✓ ¡CORRECTO!"
			)

			result_status.modulate = Color(
				0.35,
				1.0,
				0.55
			)

		else:

			result_status.text = (
				"✕ INCORRECTO"
			)

			result_status.modulate = Color(
				1.0,
				0.4,
				0.4
			)


		result_points.text = (
			"+%d"
			% points
		)


		result_time.text = (
			"Tiempo de respuesta: %.2f s"
			% reaction_time
		)


	# ========================================================
	# CREAR RANKING
	# ========================================================

	for raw_player_data in ranking:

		if typeof(raw_player_data) != TYPE_DICTIONARY:
			continue


		var player_data: Dictionary = (
			raw_player_data
		)


		_create_round_ranking_row(
			player_data
		)


	# ========================================================
	# MOSTRAR
	# ========================================================

	results_status.text = (
		"Preparando siguiente ronda..."
	)


	round_results.show()


	_play_round_results_animation()


	print(
		">>>>> SHOW RESULTS ",
		round_number,
		" | time: ",
		Time.get_ticks_msec()
	)

func _create_round_ranking_row(
	player_data: Dictionary
) -> void:

	var position := int(
		player_data.get(
			"position",
			0
		)
	)


	var nickname := str(
		player_data.get(
			"nickname",
			"Jugador"
		)
	)


	var player_id := str(
		player_data.get(
			"player_id",
			""
		)
	)


	var total_score := int(
		player_data.get(
			"total_score",
			0
		)
	)


	var is_me := (
		player_id ==
		SaveGame.player_id
	)


	# ========================================================
	# PANEL
	# ========================================================

	var panel := PanelContainer.new()


	panel.custom_minimum_size.y = 48.0


	var style := StyleBoxFlat.new()


	if is_me:

		style.bg_color = Color(
			0.24,
			0.25,
			0.45,
			1.0
		)

		style.border_color = Color(
			0.45,
			0.48,
			1.0,
			1.0
		)

		style.set_border_width_all(
			2
		)

	else:

		style.bg_color = Color(
			0.10,
			0.11,
			0.18,
			0.8
		)


	style.set_corner_radius_all(
		10
	)


	panel.add_theme_stylebox_override(
		"panel",
		style
	)


	# ========================================================
	# MARGEN
	# ========================================================

	var margin := MarginContainer.new()


	margin.add_theme_constant_override(
		"margin_left",
		14
	)

	margin.add_theme_constant_override(
		"margin_right",
		14
	)

	margin.add_theme_constant_override(
		"margin_top",
		8
	)

	margin.add_theme_constant_override(
		"margin_bottom",
		8
	)


	panel.add_child(
		margin
	)


	# ========================================================
	# FILA
	# ========================================================

	var row := HBoxContainer.new()


	row.add_theme_constant_override(
		"separation",
		12
	)


	margin.add_child(
		row
	)


	# ========================================================
	# POSICIÓN
	# ========================================================

	var position_label := Label.new()


	match position:

		1:
			position_label.text = "🥇"

		2:
			position_label.text = "🥈"

		3:
			position_label.text = "🥉"

		_:
			position_label.text = (
				"%d."
				% position
			)


	position_label.custom_minimum_size.x = 35.0


	row.add_child(
		position_label
	)


	# ========================================================
	# NOMBRE
	# ========================================================

	var name_label := Label.new()


	if is_me:

		name_label.text = (
			nickname +
			"  (TÚ)"
		)

	else:

		name_label.text = nickname


	name_label.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)


	row.add_child(
		name_label
	)


	# ========================================================
	# PUNTUACIÓN
	# ========================================================

	var score_label := Label.new()


	score_label.text = (
		str(total_score)
	)


	score_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_RIGHT
	)


	score_label.add_theme_font_size_override(
		"font_size",
		18
	)


	row.add_child(
		score_label
	)


	# ========================================================
	# AGREGAR AL RANKING
	# ========================================================

	results_list.add_child(
		panel
	)
	
func _handle_online_answer_timeout(
	data: Dictionary
) -> void:

	var correct_index := int(
		data.get(
			"correct_index",
			-1
		)
	)

	var total_score := int(
		data.get(
			"total_score",
			score
		)
	)

	game_state = GameState.REACTION

	time_remaining = 0.0
	hud.show_timer(0.0)

	for card in options:
		card.set_interactable(false)

	if (
		correct_index >= 0 and
		correct_index < options.size()
	):
		options[
			correct_index
		].show_correct()

	score = total_score

	score_display.show_score(
		score,
		0
	)

	print(
		"Tiempo agotado | ronda: ",
		data.get("round", 0),
		" | +0 puntos"
	)

func _play_round_results_animation() -> void:

	var panel := (
		round_results.get_node(
			"CenterContainer/PanelContainer"
		) as Control
	)


	if panel == null:
		return


	panel.modulate.a = 0.0

	panel.scale = Vector2(
		0.92,
		0.92
	)


	panel.pivot_offset = (
		panel.size / 2.0
	)


	var tween := create_tween()

	tween.set_parallel(
		true
	)


	tween.tween_property(
		panel,
		"modulate:a",
		1.0,
		0.2
	)


	tween.tween_property(
		panel,
		"scale",
		Vector2.ONE,
		0.28
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)

func _handle_online_match_cancelled(
	data: Dictionary
) -> void:

	game_state = GameState.IDLE
	game_over = true

	time_remaining = 0.0
	hud.show_timer(0.0)

	for card in options:
		card.set_interactable(false)

	var disconnected_name := str(
		data.get(
			"disconnected_player_nickname",
			"El otro jugador"
		)
	)

	disconnect_title.text = (
		"PARTIDA TERMINADA"
	)

	disconnect_message.text = (
		disconnected_name +
		" abandonó la partida.\n\n" +
		"No hay suficientes jugadores " +
		"para continuar."
	)

	disconnect_overlay.show()

	print(
		"PARTIDA CANCELADA | ",
		disconnected_name,
		" abandonó la partida."
	)

func _on_disconnect_menu_pressed() -> void:

	OnlineManager.disconnect_from_server()

	get_tree().change_scene_to_file(
		"res://scenes/main_menu.tscn"
	)

func _on_online_match_results(
	data: Dictionary
) -> void:

	if not online_mode:
		return

	print(
		"GameManager: MATCH_RESULTS recibido."
	)

	# Detener completamente la ronda local.
	game_over = true
	game_state = GameState.REACTION

	time_remaining = 0.0

	for card in options:
		card.set_interactable(false)

	get_tree().change_scene_to_file(
		"res://scenes/online_match_results.tscn"
	)
