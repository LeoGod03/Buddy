extends Node
class_name TrainingDataManager


const TRAINING_PATH := "user://training_data/"
const ACTIVE_MATCH_PATH := "user://training_data/active_match.json"
# URL de tu servidor.
const SERVER_URL := "https://buddy-training-api.leo-0303102001.workers.dev"

var http_request: HTTPRequest
var current_match: Dictionary = {}
var current_match_id: String = ""

var app_went_to_background: bool = false
var background_started_at: int = 0

var round_was_interrupted: bool = false
var round_interruption_duration: float = 0.0

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(TRAINING_PATH)
	)
	
	http_request = HTTPRequest.new()
	add_child(http_request)

	http_request.request_completed.connect(
		_on_request_completed
	)
	
	_recover_interrupted_match()


# ============================================================
# INICIAR PARTIDA
# ============================================================

func start_match(
	nickname: String,
	age_range: String,
	sex: String,
	language: String
) -> void:

	current_match_id = _generate_match_id()

	current_match = {
		"match_id": current_match_id,

		"player": {
			"nickname": nickname,
			"age_range": age_range,
			"sex": sex
		},

		"language": language,

		"started_at": Time.get_datetime_string_from_system(false),

		"rounds": []
	}
	_save_active_match()

	print(
		"Entrenamiento: partida iniciada -> ",
		current_match_id
	)


# ============================================================
# REGISTRAR RONDA
# ============================================================

func record_round(round_data: Dictionary) -> void:

	if current_match.is_empty():
		push_warning(
			"TrainingDataManager: no hay una partida activa."
		)
		return

	current_match["rounds"].append(round_data)
	
	_save_active_match()

	print(
		"Entrenamiento: ronda registrada -> ",
		current_match["rounds"].size()
	)

# ============================================================
# GUARDAR PARTIDA EN PROGRESO
# ============================================================

func _save_active_match() -> void:

	if current_match.is_empty():
		return

	var file := FileAccess.open(
		ACTIVE_MATCH_PATH,
		FileAccess.WRITE
	)

	if file == null:
		push_error(
			"No se pudo guardar la partida activa."
		)
		return

	file.store_string(
		JSON.stringify(
			current_match,
			"\t"
		)
	)

	file.close()


# ============================================================
# RECUPERAR PARTIDA INTERRUMPIDA
# ============================================================

func _recover_interrupted_match() -> void:

	if not FileAccess.file_exists(ACTIVE_MATCH_PATH):
		return

	var file := FileAccess.open(
		ACTIVE_MATCH_PATH,
		FileAccess.READ
	)

	if file == null:
		push_warning(
			"No se pudo leer la partida activa anterior."
		)
		return

	var text := file.get_as_text()
	file.close()

	var json := JSON.new()

	if json.parse(text) != OK:
		push_warning(
			"No se pudo interpretar active_match.json."
		)
		return

	var recovered_match = json.data

	if not recovered_match is Dictionary:
		return

	if recovered_match.is_empty():
		return

	recovered_match["finished_at"] = (
		Time.get_datetime_string_from_system(false)
	)

	recovered_match["result"] = "interrupted"

	current_match = recovered_match
	current_match_id = str(
		current_match.get("match_id", "")
	)

	print(
		"Entrenamiento: partida interrumpida recuperada -> ",
		current_match_id
	)

	_save_current_match()
	_send_current_match()

	DirAccess.remove_absolute(
		ProjectSettings.globalize_path(
			ACTIVE_MATCH_PATH
		)
	)

	current_match = {}
	current_match_id = ""

# ============================================================
# TERMINAR PARTIDA
# ============================================================

func end_match(result: String = "") -> void:

	if current_match.is_empty():
		return

	current_match["finished_at"] = (
		Time.get_datetime_string_from_system(false)
	)

	current_match["result"] = result

	_save_current_match()

	print(
		"Entrenamiento: partida guardada -> ",
		current_match_id
	)
	if FileAccess.file_exists(ACTIVE_MATCH_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(
				ACTIVE_MATCH_PATH
			)
		)
	
	_send_current_match()

	current_match.clear()
	current_match_id = ""


# ============================================================
# GUARDAR JSON
# ============================================================

func _save_current_match() -> void:

	if current_match.is_empty():
		return

	var file_path := (
		TRAINING_PATH
		+ "match_"
		+ current_match_id
		+ ".json"
	)

	var file := FileAccess.open(
		file_path,
		FileAccess.WRITE
	)

	if file == null:

		push_error(
			"No se pudo guardar la partida de entrenamiento."
		)

		return

	file.store_string(
		JSON.stringify(
			current_match,
			"\t"
		)
	)

	file.close()


# ============================================================
# ENVIAR PARTIDA AL SERVIDOR
# ============================================================

func _send_current_match() -> void:

	if current_match.is_empty():
		return

	var headers := PackedStringArray([
		"Content-Type: application/json"
	])

	var body := JSON.stringify(current_match)

	var error := http_request.request(
		SERVER_URL,
		headers,
		HTTPClient.METHOD_POST,
		body
	)

	if error != OK:
		push_warning(
			"No se pudo iniciar el envío de la partida. Error: "
			+ str(error)
		)
		return

	print(
		"Entrenamiento: enviando partida al servidor -> ",
		current_match_id
	)

# ============================================================
# RESPUESTA DEL SERVIDOR
# ============================================================

func _on_request_completed(
	result: int,
	response_code: int,
	headers: PackedStringArray,
	body: PackedByteArray
) -> void:

	var response_text := body.get_string_from_utf8()

	if result != HTTPRequest.RESULT_SUCCESS:
		push_warning(
			"Error de conexión al enviar datos. Resultado: "
			+ str(result)
		)
		return

	if response_code < 200 or response_code >= 300:
		push_warning(
			"El servidor rechazó la partida. Código HTTP: "
			+ str(response_code)
			+ " | Respuesta: "
			+ response_text
		)
		return

	print(
		"Entrenamiento: partida enviada correctamente."
	)

	print(
		"Servidor: ",
		response_text
	)

# ============================================================
# ID DE PARTIDA
# ============================================================

func _generate_match_id() -> String:

	return (
		str(Time.get_unix_time_from_system())
		+ "_"
		+ str(randi())
	)

# ============================================================
# ESTADO DE LA APLICACIÓN
# ============================================================

func _notification(what: int) -> void:

	match what:

		NOTIFICATION_APPLICATION_PAUSED:
			_on_app_paused()

		NOTIFICATION_APPLICATION_RESUMED:
			_on_app_resumed()

		NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			_on_app_paused()

		NOTIFICATION_WM_WINDOW_FOCUS_IN:
			_on_app_resumed()
			
			
func _on_app_paused() -> void:

	if current_match.is_empty():
		return

	app_went_to_background = true
	background_started_at = Time.get_ticks_msec()

	print(
		"Entrenamiento: aplicación enviada a segundo plano."
	)


func _on_app_resumed() -> void:

	if not app_went_to_background:
		return

	var background_duration := (
		Time.get_ticks_msec() - background_started_at
	) / 1000.0

	app_went_to_background = false
	background_started_at = 0

	round_was_interrupted = true
	round_interruption_duration += background_duration

	print(
		"Entrenamiento: aplicación reanudada después de ",
		background_duration,
		" segundos."
	)
	

func get_round_interruption_data() -> Dictionary:

	var data := {
		"occurred": round_was_interrupted,
		"duration": round_interruption_duration
	}

	round_was_interrupted = false
	round_interruption_duration = 0.0

	return data
