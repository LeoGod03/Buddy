extends Node


signal connected
signal disconnected
signal server_message(data: Dictionary)
signal online_round_started(data: Dictionary)
signal match_results_received(data: Dictionary)
signal rematch_status_received(data: Dictionary)
signal rematch_started(data: Dictionary)

const SERVER_URL := \
	"wss://buddy-training-api.leo-0303102001.workers.dev/online"

const MATCH_SERVER_URL := \
	"wss://buddy-training-api.leo-0303102001.workers.dev/online/match"
	
	
var current_match_id: String = ""
var connecting_to_match: bool = false
var connection_type: String = "matchmaker"

var socket: WebSocketPeer
var is_connected: bool = false
var last_match_results: Dictionary = {}

func connect_to_server() -> void:
	if is_connected:
		print("OnlineManager: Ya estamos conectados.")
		return

	connection_type = "matchmaker"
	socket = WebSocketPeer.new()

	var error := socket.connect_to_url(SERVER_URL)

	if error != OK:
		print(
			"OnlineManager: Error iniciando conexión: ",
			error
		)
		socket = null
		return

	print("OnlineManager: Conectando...")


func _process(_delta: float) -> void:
	if socket == null:
		return

	socket.poll()

	var state := socket.get_ready_state()

	match state:

		WebSocketPeer.STATE_OPEN:
			if !is_connected:

				is_connected = true

				print(
					"OnlineManager: Conectado a ",
					connection_type
				)

				if connection_type == "match":
					send_message({
						"type": "JOIN_MATCH",
						"session_token": SaveGame.session_token
					})
				else:
					connected.emit()

			_read_messages()


		WebSocketPeer.STATE_CLOSED:

			var close_code := socket.get_close_code()
			var close_reason := socket.get_close_reason()

			print(
				"OnlineManager: WebSocket cerrado. ",
				"Code: ",
				close_code,
				" Reason: ",
				close_reason
			)

			is_connected = false
			socket = null

			if connecting_to_match:
				connecting_to_match = false
				_connect_to_match()
			else:
				disconnected.emit()


func _read_messages() -> void:
	while socket.get_available_packet_count() > 0:

		var packet := socket.get_packet()
		var text := packet.get_string_from_utf8()

		print(
			"OnlineManager <- ",
			text
		)

		var json := JSON.new()

		if json.parse(text) != OK:
			print(
				"OnlineManager: JSON inválido."
			)
			continue

		var data = json.data

		if typeof(data) != TYPE_DICTIONARY:
			continue


		var message_type: String = data.get("type", "")

		match message_type:

			"CONNECTED":
				_join_queue()

			"MATCH_FOUND":
				_handle_match_found(data)

			"ROOM_JOINED":
				print(
					"OnlineManager: Entramos a la sala ",
					data.get("match_id", "")
				)

			"ROOM_STATUS":
				print(
					"OnlineManager: Jugadores en sala: ",
					data.get("connected_players", 0),
					"/",
					data.get("expected_players", 0)
				)
				
			"MATCH_READY":
				print(
					"OnlineManager: ¡Partida lista!"
				)

				print(
					"Jugadores: ",
					data.get("players", [])
				)
			"ROUND_START":
				_handle_round_start(data)
				
			"ANSWER_REJECTED":
				print(
					"OnlineManager: respuesta rechazada: ",
					data.get("reason", "")
				)
			"MATCH_RESULTS":
				print(
					"OnlineManager: resultados finales recibidos"
				)

				last_match_results = data.duplicate(true)

				print(
					"Ranking final: ",
					last_match_results.get(
						"ranking",
						[]
					)
				)

				match_results_received.emit(
					last_match_results)
					
			"REMATCH_STATUS":

				print(
					"OnlineManager: REMATCH_STATUS | ",
					data.get("ready_count", 0),
					"/",
					data.get("required_count", 0)
				)

				rematch_status_received.emit(data)
				
			"REMATCH_START":

				print(
					"OnlineManager: REMATCH_START recibido."
				)

				rematch_started.emit(data)

		server_message.emit(data)

func send_message(data: Dictionary) -> void:
	if socket == null:
		return

	if socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return

	var text := JSON.stringify(data)

	socket.send_text(text)

	print(
		"OnlineManager -> ",
		text
	)


func disconnect_from_server() -> void:
	if socket == null:
		return

	socket.close()

func _join_queue() -> void:
	if SaveGame.session_token.is_empty():
		print(
			"OnlineManager: No existe una sesión válida."
		)
		return

	send_message({
		"type": "JOIN_QUEUE",
		"session_token": SaveGame.session_token
	})

func _handle_match_found(data: Dictionary) -> void:

	current_match_id = str(
		data.get("match_id", "")
	)

	if current_match_id.is_empty():
		print(
			"OnlineManager: MATCH_FOUND sin match_id."
		)
		return

	print(
		"OnlineManager: Partida encontrada: ",
		current_match_id
	)

	connecting_to_match = true

	if socket != null:
		socket.close()
		
func _connect_to_match() -> void:

	if current_match_id.is_empty():
		print(
			"OnlineManager: No existe match_id."
		)
		return
	connection_type = "match"
	socket = WebSocketPeer.new()

	var url := (
		MATCH_SERVER_URL +
		"?match_id=" +
		current_match_id
	)

	print(
		"OnlineManager: Conectando a GameMatch..."
	)

	var error := socket.connect_to_url(url)

	if error != OK:
		print(
			"OnlineManager: Error conectando a GameMatch: ",
			error
		)

		socket = null

func _handle_round_start(data: Dictionary) -> void:
	print(
		"OnlineManager: Ronda online ",
		data.get("round", 0)
	)

	online_round_started.emit(data)

func send_player_ready() -> void:

	if socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		push_error(
			"OnlineManager: no hay conexión para enviar PLAYER_READY."
		)
		return

	var message := {
		"type": "PLAYER_READY"
	}

	socket.send_text(
		JSON.stringify(message)
	)

	print(
		"OnlineManager: PLAYER_READY enviado."
	)

func send_game_loaded() -> void:

	if socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		push_error(
			"OnlineManager: no hay conexión para enviar GAME_LOADED."
		)
		return

	var message := {
		"type": "GAME_LOADED"
	}

	socket.send_text(
		JSON.stringify(message)
	)

	print(
		"OnlineManager: GAME_LOADED enviado."
	)
	
func send_answer(
	round_number: int,
	selected_index: int
) -> void:

	if socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		push_error(
			"OnlineManager: no hay conexión para enviar ANSWER."
		)
		return

	var message := {
		"type": "ANSWER",
		"round": round_number,
		"selected_index": selected_index
	}

	socket.send_text(
		JSON.stringify(message)
	)

	print(
		"OnlineManager: ANSWER enviada | ronda: ",
		round_number,
		" | opción: ",
		selected_index
	)

func request_rematch() -> void:

	if socket == null:
		push_warning(
			"OnlineManager: no hay conexión para solicitar revancha."
		)
		return

	var message := {
		"type": "REMATCH_READY"
	}

	socket.send_text(
		JSON.stringify(message)
	)

	print(
		"OnlineManager: REMATCH_READY enviado."
	)
