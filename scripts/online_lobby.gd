extends Control


@onready var title_label: Label = %TitleLabel
@onready var players_label: Label = %PlayersLabel
@onready var status_label: Label = %StatusLabel
@onready var cancel_button: Button = %CancelButton
@onready var match_progress: ProgressBar = %MatchProgress
var matchmaking_active: bool = false
var matchmaking_duration: float = 15.0
var matchmaking_elapsed: float = 0.0
var leaving_for_match: bool = false

func _ready() -> void:

	OnlineManager.server_message.connect(
		_on_server_message
	)

	cancel_button.pressed.connect(
		_on_cancel_pressed
	)

	players_label.text = "0 / 10 jugadores"
	status_label.text = "Conectando..."

	OnlineManager.connect_to_server()
	match_progress.min_value = 0.0
	match_progress.max_value = matchmaking_duration
	match_progress.value = 0.0

func _process(delta: float) -> void:

	if !matchmaking_active:
		return

	matchmaking_elapsed += delta

	matchmaking_elapsed = minf(
		matchmaking_elapsed,
		matchmaking_duration
	)

	match_progress.value = matchmaking_elapsed

func _on_server_message(
	data: Dictionary
) -> void:

	var message_type := str(
		data.get("type", "")
	)

	match message_type:

		"QUEUE_JOINED":
			status_label.text = \
				"Esperando jugadores..."

		"QUEUE_STATUS":

			var players := int(
				data.get(
					"players_waiting",
					0
				)
			)

			players_label.text = (
				str(players) +
				" / 10 jugadores"
			)

		"MATCHMAKING_STARTED":

			matchmaking_duration = float(
				data.get("wait_time", 15)
			)

			matchmaking_elapsed = 0.0
			matchmaking_active = true

			match_progress.min_value = 0.0
			match_progress.max_value = matchmaking_duration
			match_progress.value = 0.0

			status_label.text = "Buscando partida..."

		"WAITING_FOR_PLAYERS":
			status_label.text = \
				"Esperando más jugadores..."

			matchmaking_active = false
			match_progress.value = match_progress.max_value

			status_label.text = "¡Partida encontrada!"
			cancel_button.disabled = true
			
		"MATCHMAKING_CANCELLED":
			matchmaking_active = false
			matchmaking_elapsed = 0.0

			match_progress.value = 0.0

			status_label.text = \
				"Esperando otro jugador..."
				
		"MATCH_READY":

			leaving_for_match = true

			status_label.text = \
				"¡Todos los jugadores están listos!"

			get_tree().change_scene_to_file(
				"res://scenes/online_rules.tscn"
			)

func _on_cancel_pressed() -> void:

	matchmaking_active = false

	OnlineManager.disconnect_from_server()

	get_tree().change_scene_to_file(
		"res://scenes/main.tscn"
	)

func _exit_tree() -> void:
	if !leaving_for_match:
		OnlineManager.disconnect_from_server()
