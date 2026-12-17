extends Control


# ============================================================
# NODOS
# ============================================================

@onready var title_label: Label = %TitleLabel
@onready var subtitle_label: Label = %SubtitleLabel

@onready var players_label: Label = %PlayersLabel
@onready var players_bar: ProgressBar = %PlayersBar

@onready var status_label: Label = %StatusLabel
@onready var time_label: Label = %TimeLabel
@onready var tip_label: Label = %TipLabel

@onready var cancel_button: Button = %CancelButton
@onready var match_progress: ProgressBar = %MatchProgress
@onready var match_card: PanelContainer = %MatchCard

# ============================================================
# CONFIGURACIÓN
# ============================================================

const MAX_PLAYERS := 10


var matchmaking_active: bool = false

var matchmaking_duration: float = 15.0
var matchmaking_elapsed: float = 0.0

var leaving_for_match: bool = false

var players_tween: Tween

var intro_tween: Tween
var status_tween: Tween
var player_pulse_tween: Tween

var dots_elapsed: float = 0.0
var dots_count: int = 0

var last_players_count: int = 0

const DOTS_INTERVAL := 0.4

# ============================================================
# READY
# ============================================================

func _ready() -> void:

	if not OnlineManager.server_message.is_connected(
		_on_server_message
	):
		OnlineManager.server_message.connect(
			_on_server_message
		)


	if not cancel_button.pressed.is_connected(
		_on_cancel_pressed
	):
		cancel_button.pressed.connect(
			_on_cancel_pressed
		)


	# --------------------------------------------------------
	# TEXTOS INICIALES
	# --------------------------------------------------------

	title_label.text = "BUDDY ONLINE"

	subtitle_label.text = (
		"Encuentra jugadores y compite"
	)

	players_label.text = (
		"0 / %d JUGADORES"
		% MAX_PLAYERS
	)

	status_label.text = "CONECTANDO..."

	time_label.text = ""

	tip_label.text = (
		"La partida comenzará cuando haya "
		+ "suficientes jugadores."
	)


	# --------------------------------------------------------
	# BARRA DE JUGADORES
	# --------------------------------------------------------

	players_bar.min_value = 0.0
	players_bar.max_value = float(MAX_PLAYERS)
	players_bar.value = 0.0


	# --------------------------------------------------------
	# BARRA DE MATCHMAKING
	# --------------------------------------------------------

	match_progress.min_value = 0.0
	match_progress.max_value = matchmaking_duration
	match_progress.value = 0.0


	# --------------------------------------------------------
	# CONECTAR
	# --------------------------------------------------------

	OnlineManager.connect_to_server()
	_play_intro_animation()


# ============================================================
# PROCESS
# ============================================================

func _process(delta: float) -> void:

	if not matchmaking_active:
		return


	matchmaking_elapsed += delta

	matchmaking_elapsed = minf(
		matchmaking_elapsed,
		matchmaking_duration
	)


	match_progress.value = (
		matchmaking_elapsed
	)


	var remaining := maxi(
		ceili(
			matchmaking_duration -
			matchmaking_elapsed
		),
		0
	)


	time_label.text = (
		"%02d s"
		% remaining
	)


	# --------------------------------------------------------
	# PUNTOS ANIMADOS
	# --------------------------------------------------------

	dots_elapsed += delta

	if dots_elapsed >= DOTS_INTERVAL:

		dots_elapsed = 0.0

		dots_count += 1

		if dots_count > 3:
			dots_count = 0


		status_label.text = (
			"BUSCANDO PARTIDA"
			+ ".".repeat(dots_count)
		)

func _play_intro_animation() -> void:

	if intro_tween != null:
		intro_tween.kill()

	match_card.modulate.a = 0.0
	match_card.scale = Vector2(0.92, 0.92)

	match_card.pivot_offset = (
		match_card.size / 2.0
	)

	intro_tween = create_tween()
	intro_tween.set_parallel(true)

	intro_tween.tween_property(
		match_card,
		"modulate:a",
		1.0,
		0.25
	)

	intro_tween.tween_property(
		match_card,
		"scale",
		Vector2.ONE,
		0.35
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)

# ============================================================
# MENSAJES DEL SERVIDOR
# ============================================================

func _on_server_message(
	data: Dictionary
) -> void:

	var message_type := str(
		data.get(
			"type",
			""
		)
	)


	match message_type:


		# ====================================================
		# ENTRAMOS A LA COLA
		# ====================================================

		"QUEUE_JOINED":

			status_label.text = (
				"ESPERANDO JUGADORES..."
			)

			tip_label.text = (
				"Buscando jugadores disponibles."
			)


		# ====================================================
		# CANTIDAD DE JUGADORES
		# ====================================================

		"QUEUE_STATUS":

			var players := int(
				data.get(
					"players_waiting",
					0
				)
			)


			players_label.text = (
				"%d / %d JUGADORES"
				% [
					players,
					MAX_PLAYERS
				]
			)


			_animate_players_bar(
				players
			)
			
			if players > last_players_count:
				_play_player_joined_animation()

			last_players_count = players


		# ====================================================
		# COMIENZA MATCHMAKING
		# ====================================================

		"MATCHMAKING_STARTED":

			matchmaking_duration = float(
				data.get(
					"wait_time",
					15
				)
			)


			matchmaking_elapsed = 0.0
			matchmaking_active = true


			match_progress.min_value = 0.0

			match_progress.max_value = (
				matchmaking_duration
			)

			match_progress.value = 0.0


			status_label.text = (
				"BUSCANDO PARTIDA..."
			)


			time_label.text = (
				"%02d s"
				% ceili(
					matchmaking_duration
				)
			)


			tip_label.text = (
				"Estamos reuniendo jugadores "
				+ "para comenzar."
			)


		# ====================================================
		# TODAVÍA FALTAN JUGADORES
		# ====================================================

		"WAITING_FOR_PLAYERS":

			matchmaking_active = false
			matchmaking_elapsed = 0.0

			match_progress.value = 0.0


			status_label.text = (
				"ESPERANDO MÁS JUGADORES..."
			)


			time_label.text = ""


			tip_label.text = (
				"Necesitamos más jugadores "
				+ "para comenzar."
			)


			cancel_button.disabled = false


		# ====================================================
		# MATCHMAKING CANCELADO / REINICIADO
		# ====================================================

		"MATCHMAKING_CANCELLED":

			matchmaking_active = false
			matchmaking_elapsed = 0.0


			match_progress.value = 0.0


			status_label.text = (
				"ESPERANDO OTRO JUGADOR..."
			)


			time_label.text = ""


			tip_label.text = (
				"La búsqueda continuará "
				+ "automáticamente."
			)


			cancel_button.disabled = false


		# ====================================================
		# PARTIDA LISTA
		# ====================================================

		"MATCH_READY":

			if leaving_for_match:
				return

			leaving_for_match = true
			matchmaking_active = false


			status_label.text = (
				"¡PARTIDA ENCONTRADA!"
			)

			tip_label.text = (
				"¡Prepárate!"
			)

			time_label.text = ""

			cancel_button.disabled = true

			match_progress.value = (
				match_progress.max_value
			)


			await _play_match_found_animation()


			get_tree().change_scene_to_file(
				"res://scenes/online_rules.tscn"
			)

func _play_player_joined_animation() -> void:

	if player_pulse_tween != null:
		player_pulse_tween.kill()


	players_label.scale = Vector2.ONE

	players_label.pivot_offset = (
		players_label.size / 2.0
	)


	player_pulse_tween = create_tween()

	player_pulse_tween.set_trans(
		Tween.TRANS_BACK
	)

	player_pulse_tween.set_ease(
		Tween.EASE_OUT
	)


	player_pulse_tween.tween_property(
		players_label,
		"scale",
		Vector2(1.12, 1.12),
		0.12
	)


	player_pulse_tween.tween_property(
		players_label,
		"scale",
		Vector2.ONE,
		0.18
	)
# ============================================================
# ANIMACIÓN DE JUGADORES
# ============================================================
func _play_match_found_animation() -> void:

	if status_tween != null:
		status_tween.kill()


	status_label.scale = Vector2.ONE

	status_label.pivot_offset = (
		status_label.size / 2.0
	)


	status_tween = create_tween()


	status_tween.tween_property(
		status_label,
		"scale",
		Vector2(1.18, 1.18),
		0.16
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)


	status_tween.tween_property(
		status_label,
		"scale",
		Vector2.ONE,
		0.18
	)


	await status_tween.finished


	await get_tree().create_timer(
		0.5
	).timeout

func _animate_players_bar(
	players: int
) -> void:

	if players_tween != null:
		players_tween.kill()


	players_tween = create_tween()


	players_tween.set_trans(
		Tween.TRANS_QUAD
	)


	players_tween.set_ease(
		Tween.EASE_OUT
	)


	players_tween.tween_property(
		players_bar,
		"value",
		float(players),
		0.25
	)


# ============================================================
# CANCELAR
# ============================================================

func _on_cancel_pressed() -> void:

	if leaving_for_match:
		return


	cancel_button.disabled = true

	matchmaking_active = false


	status_label.text = (
		"SALIENDO..."
	)


	time_label.text = ""


	OnlineManager.disconnect_from_server()


	get_tree().change_scene_to_file(
		"res://scenes/main.tscn"
	)


# ============================================================
# SALIR DE LA ESCENA
# ============================================================

func _exit_tree() -> void:

	if not leaving_for_match:

		OnlineManager.disconnect_from_server()
