extends Control


@onready var scene_container: Control = $SceneContainer
@onready var session_request: HTTPRequest = %SessionRequest

const WORKER_URL := \
	"https://buddy-training-api.leo-0303102001.workers.dev"

func _ready() -> void:
	SaveGame.load_game()

	if SaveGame.session_token.is_empty():
		show_profile_setup()
		return
		
	if not session_request.request_completed.is_connected(
		_on_session_request_completed
	):
		session_request.request_completed.connect(
			_on_session_request_completed
		)

	_validate_session()

func show_main_menu() -> void:
	_clear_scene()

	var menu := preload(
		"res://scenes/main_menu.tscn"
	).instantiate()

	scene_container.add_child(menu)

	menu.play_pressed.connect(start_game)
	menu.settings_pressed.connect(show_settings)
	menu.statistics_pressed.connect(show_statistics)

func start_game() -> void:
	print("Main recibió play_pressed")

	_clear_scene()

	var gameplay := preload(
		"res://scenes/gameplay.tscn"
	).instantiate()

	scene_container.add_child(gameplay)


func _clear_scene() -> void:
	for child in scene_container.get_children():
		child.queue_free()

func show_settings() -> void:

	_clear_scene()

	var settings := preload(
		"res://scenes/settings_menu.tscn"
	).instantiate()

	scene_container.add_child(settings)

	settings.back_pressed.connect(show_main_menu)

func show_statistics() -> void:

	_clear_scene()

	var statistics := preload(
		"res://scenes/statics_menu.tscn"
	).instantiate()

	scene_container.add_child(statistics)

	statistics.back_pressed.connect(
		show_main_menu
	)

func show_profile_setup() -> void:
	_clear_scene()

	var profile_setup := preload(
		"res://scenes/profile_setup.tscn"
	).instantiate()

	scene_container.add_child(profile_setup)

	profile_setup.profile_completed.connect(
		show_main_menu
	)
	
func _validate_session() -> void:
	var data := {
		"session_token": SaveGame.session_token
	}

	var body := JSON.stringify(data)

	var headers := PackedStringArray([
		"Content-Type: application/json"
	])

	var error := session_request.request(
		WORKER_URL + "/session",
		headers,
		HTTPClient.METHOD_POST,
		body
	)

	if error != OK:
		print(
			"No se pudo iniciar la validación de sesión: ",
			error
		)
		show_profile_setup()
		
func _on_session_request_completed(
	result: int,
	response_code: int,
	_headers: PackedStringArray,
	body: PackedByteArray
) -> void:

	# Error de red.
	if result != HTTPRequest.RESULT_SUCCESS:
		print(
			"No se pudo validar la sesión. Error: ",
			result
		)

		show_profile_setup()
		return


	var response_text := body.get_string_from_utf8()

	var json := JSON.new()
	var parse_error := json.parse(response_text)

	if parse_error != OK:
		print("Respuesta inválida al validar sesión.")
		show_profile_setup()
		return


	var response = json.data

	if typeof(response) != TYPE_DICTIONARY:
		print("Respuesta inesperada al validar sesión.")
		show_profile_setup()
		return


	# ==========================================
	# SESIÓN INVÁLIDA O EXPIRADA
	# ==========================================

	if response_code == 401:
		print(
			"Sesión inválida o expirada: ",
			response.get("error", "")
		)

		_clear_local_session()
		show_profile_setup()
		return


	# ==========================================
	# OTRO ERROR DEL SERVIDOR
	# ==========================================

	if response_code < 200 or response_code >= 300:
		print(
			"No se pudo validar la sesión. HTTP: ",
			response_code
		)

		show_profile_setup()
		return


	# ==========================================
	# SESIÓN VÁLIDA
	# ==========================================

	if response.get("success", false) != true:
		print("El servidor no confirmó la sesión.")
		show_profile_setup()
		return


	SaveGame.player_id = str(
		response.get(
			"player_id",
			SaveGame.player_id
		)
	)

	SaveGame.player_nickname = str(
		response.get(
			"nickname",
			SaveGame.player_nickname
		)
	)

	SaveGame.player_age_range = str(
		response.get(
			"age_range",
			SaveGame.player_age_range
		)
	)

	SaveGame.player_sex = str(
		response.get(
			"sex",
			SaveGame.player_sex
		)
	)

	SaveGame.session_expires_at = str(
		response.get(
			"session_expires_at",
			SaveGame.session_expires_at
		)
	)

	SaveGame.profile_configured = true
	SaveGame.save_game()

	print(
		"Sesión restaurada: ",
		SaveGame.player_nickname
	)

	show_main_menu()
	


func _clear_local_session() -> void:
	SaveGame.session_token = ""
	SaveGame.session_expires_at = ""

	SaveGame.profile_configured = false

	SaveGame.save_game()	
