extends Control

signal profile_completed


# ============================================================
# HEADER
# ============================================================
@onready var privacy_label: Label = %PrivacyLabel
@onready var subtitle_label: Label = %SubtitleLabel
@onready var nickname_label: Label = %NicknameLabel
@onready var password_label: Label = %PasswordLabel
@onready var confirm_password_label: Label = %ConfirmPasswordLabel
@onready var age_label = %AgeLabel
@onready var sex_label = %SexLabel
@onready var login_password_label : Label = %LoginPasswordLabel
# ============================================================
# CONTENEDORES
# ============================================================

@onready var register_container: VBoxContainer = %RegisterContainer
@onready var login_container: VBoxContainer = %LoginContainer


# ============================================================
# REGISTRO
# ============================================================

@onready var nickname_input: LineEdit = %NickNameInput
@onready var password_input: LineEdit = %PasswordInput
@onready var confirm_password_input: LineEdit = %ConfirmPasswordInput

@onready var age_range_option: OptionButton = %AgeRangeOption
@onready var sex_option: OptionButton = %SexOption

@onready var nickname_status_label: Label = %NicknameStatusLabel
@onready var continue_button: Button = %ContinueButton

@onready var register_request: HTTPRequest = $RegisterRequest


# ============================================================
# LOGIN
# ============================================================

@onready var login_nickname_input: LineEdit = %LoginNicknameInput
@onready var login_password_input: LineEdit = %LoginPasswordInput

@onready var login_status_label: Label = %LoginStatusLabel
@onready var login_button: Button = %LoginButton

@onready var login_request: HTTPRequest = $LoginRequest


# ============================================================
# CAMBIO DE MODO
# ============================================================

@onready var mode_question_label: Label = %ModeQuestionLabel
@onready var mode_button: Button = %ModeButton


# ============================================================
# SERVIDOR
# ============================================================

const WORKER_URL := \
	"https://buddy-training-api.leo-0303102001.workers.dev"

const key = "buddy.setup."
# ============================================================
# VALORES DEL PERFIL
# ============================================================

const AGE_RANGE_VALUES: Array[String] = [
	"",
	"under_18",
	"18_24",
	"25_34",
	"35_44",
	"45_54",
	"55_plus"
]

const SEX_VALUES: Array[String] = [
	"",
	"male",
	"female",
	"prefer_not_to_say"
]


# ============================================================
# ESTADO
# ============================================================

enum AccountMode {
	REGISTER,
	LOGIN
}

var current_mode: AccountMode = AccountMode.REGISTER


# Datos temporales del registro.
var pending_nickname: String = ""
var pending_age_range: String = ""
var pending_sex: String = ""


# ============================================================
# READY
# ============================================================

func _ready() -> void:

	_setup_age_ranges()
	_setup_sex_options()


	# --------------------------------------------------------
	# BOTONES
	# --------------------------------------------------------

	if not continue_button.pressed.is_connected(
		_on_continue_pressed
	):
		continue_button.pressed.connect(
			_on_continue_pressed
		)


	if not login_button.pressed.is_connected(
		_on_login_pressed
	):
		login_button.pressed.connect(
			_on_login_pressed
		)


	if not mode_button.pressed.is_connected(
		_on_mode_button_pressed
	):
		mode_button.pressed.connect(
			_on_mode_button_pressed
		)


	# --------------------------------------------------------
	# HTTP REQUESTS
	# --------------------------------------------------------

	if not register_request.request_completed.is_connected(
		_on_register_request_completed
	):
		register_request.request_completed.connect(
			_on_register_request_completed
		)


	if not login_request.request_completed.is_connected(
		_on_login_request_completed
	):
		login_request.request_completed.connect(
			_on_login_request_completed
		)


	# --------------------------------------------------------
	# ENTER EN LOGIN
	# --------------------------------------------------------

	if not login_password_input.text_submitted.is_connected(
		_on_login_password_submitted
	):
		login_password_input.text_submitted.connect(
			_on_login_password_submitted
		)


	# --------------------------------------------------------
	# ESTADO INICIAL
	# --------------------------------------------------------
	subtitle_label.text = tr(key + "subtitle")
	password_label.text = tr(key+"password")
	password_input.placeholder_text = tr(key + "password_placeholder")
	confirm_password_label.text = tr(key + "confirm_password")
	confirm_password_input.placeholder_text = tr(key + "confirm_password_placeholder")
	age_label.text = tr(key + "age")
	sex_label.text = tr(key + "sex")
	continue_button.text = tr(key + "button")
	login_password_label.text = tr(key + "password")
	login_password_input.placeholder_text = tr("buddy.login.password_placeholder")
	login_nickname_input.placeholder_text = tr("buddy.login.nickname_placeholder")
	privacy_label.text = tr(key + "privacy")
	_show_register_mode()


# ============================================================
# CAMBIO ENTRE REGISTRO / LOGIN
# ============================================================

func _on_mode_button_pressed() -> void:

	if current_mode == AccountMode.REGISTER:
		_show_login_mode()
	else:
		_show_register_mode()


func _show_register_mode() -> void:

	current_mode = AccountMode.REGISTER

	register_container.show()
	login_container.hide()
	
	subtitle_label.text = tr(key + "subtitle")

	mode_question_label.text = tr(key + "question")

	mode_button.text = tr(key + "mode")

	nickname_status_label.text = ""
	login_status_label.text = ""


func _show_login_mode() -> void:

	current_mode = AccountMode.LOGIN

	register_container.hide()
	login_container.show()

	subtitle_label.text = tr(key + "subtitle2")

	mode_question_label.text = tr(key + "question2")

	mode_button.text = tr(key + "mode2")

	nickname_status_label.text = ""
	login_status_label.text = ""

	login_nickname_input.grab_focus()


# ============================================================
# REGISTRO
# ============================================================

func _on_continue_pressed() -> void:

	nickname_status_label.text = ""

	var nickname := (
		nickname_input.text.strip_edges()
	)

	var password := password_input.text

	var confirm_password := (
		confirm_password_input.text
	)


	# --------------------------------------------------------
	# NICKNAME
	# --------------------------------------------------------

	if nickname.is_empty():

		nickname_status_label.text = (
			tr(key + "error.nickname_empty")
		)

		return


	if nickname.length() < 3:

		nickname_status_label.text = (
			tr(key + "error.nickname_length")
		)

		return


	if nickname.length() > 20:

		nickname_status_label.text = (
			tr(key + "error.nickname_long")
		)

		return


	# --------------------------------------------------------
	# CONTRASEÑA
	# --------------------------------------------------------

	if password.is_empty():

		nickname_status_label.text = (
			tr(key + "error.password_empty")
		)

		return


	if password.length() < 8:

		nickname_status_label.text = (
			tr(key + "error.password_length")
		)

		return


	if password.length() > 128:

		nickname_status_label.text = (
			tr(key + "error.password_long")
		)

		return


	if password != confirm_password:

		nickname_status_label.text = (
			tr(key + "error.password_match")
		)

		return


	# --------------------------------------------------------
	# EDAD
	# --------------------------------------------------------

	if age_range_option.selected == 0:

		nickname_status_label.text = (
			tr(key + "age.instructions")
		)

		return


	# --------------------------------------------------------
	# SEXO
	# --------------------------------------------------------

	if sex_option.selected == 0:

		nickname_status_label.text = (
			tr(key + "sex.instructions")
		)

		return


	var age_range := AGE_RANGE_VALUES[
		age_range_option.selected
	]

	var sex := SEX_VALUES[
		sex_option.selected
	]


	# --------------------------------------------------------
	# GUARDAR TEMPORALMENTE
	# --------------------------------------------------------

	pending_nickname = nickname
	pending_age_range = age_range
	pending_sex = sex


	# --------------------------------------------------------
	# DATOS
	# --------------------------------------------------------

	var data := {
		"player_id": SaveGame.player_id,
		"nickname": nickname,
		"password": password,
		"age_range": age_range,
		"sex": sex
	}


	var body := JSON.stringify(data)

	var headers := PackedStringArray([
		"Content-Type: application/json"
	])


	continue_button.disabled = true
	mode_button.disabled = true

	nickname_status_label.text = (
		"Creando cuenta..."
	)


	print(
		"Registrando usuario: ",
		nickname
	)


	var error := register_request.request(
		WORKER_URL + "/register-user",
		headers,
		HTTPClient.METHOD_POST,
		body
	)


	if error != OK:

		continue_button.disabled = false
		mode_button.disabled = false

		nickname_status_label.text = (
			"No se pudo conectar con el servidor."
		)

		print(
			"No se pudo iniciar la petición: ",
			error
		)


# ============================================================
# RESPUESTA DEL REGISTRO
# ============================================================

func _on_register_request_completed(
	result: int,
	response_code: int,
	_headers: PackedStringArray,
	body: PackedByteArray
) -> void:

	continue_button.disabled = false
	mode_button.disabled = false


	# --------------------------------------------------------
	# ERROR DE CONEXIÓN
	# --------------------------------------------------------

	if result != HTTPRequest.RESULT_SUCCESS:

		nickname_status_label.text = (
			"No se pudo conectar con el servidor."
		)

		print(
			"Error de conexión con el servidor: ",
			result
		)

		return


	var response_text := (
		body.get_string_from_utf8()
	)


	print("===== REGISTER RESPONSE =====")
	print("HTTP: ", response_code)
	print(response_text)


	# --------------------------------------------------------
	# JSON
	# --------------------------------------------------------

	var json := JSON.new()

	var parse_error := json.parse(
		response_text
	)


	if parse_error != OK:

		nickname_status_label.text = (
			"Respuesta inválida del servidor."
		)

		return


	var response = json.data


	if typeof(response) != TYPE_DICTIONARY:

		nickname_status_label.text = (
			"Respuesta inesperada del servidor."
		)

		return


	# --------------------------------------------------------
	# ERRORES CONOCIDOS
	# --------------------------------------------------------

	if response_code == 409:

		var error_code := str(
			response.get(
				"error",
				""
			)
		)


		if error_code == "nickname_taken":

			nickname_status_label.text = (
				"Ese nickname ya está en uso."
			)

			return


		if error_code == "player_already_registered":

			nickname_status_label.text = (
				"Ya existe una cuenta en esta instalación. "
				+ "Intenta iniciar sesión."
			)

			return


	# --------------------------------------------------------
	# OTROS ERRORES
	# --------------------------------------------------------

	if (
		response_code < 200 or
		response_code >= 300
	):

		nickname_status_label.text = (
			"No se pudo crear la cuenta."
		)

		print(
			"Error del servidor: ",
			response.get(
				"error",
				"unknown_error"
			)
		)

		return


	# --------------------------------------------------------
	# REGISTRO CORRECTO
	# --------------------------------------------------------

	if response.get(
		"success",
		false
	) != true:

		nickname_status_label.text = (
			"El servidor no confirmó el registro."
		)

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
			pending_nickname
		)
	)


	SaveGame.player_age_range = str(
		response.get(
			"age_range",
			pending_age_range
		)
	)


	SaveGame.player_sex = str(
		response.get(
			"sex",
			pending_sex
		)
	)
	
	SaveGame.session_token = str(
		response.get(
			"session_token",
			""
		)
	)

	SaveGame.session_expires_at = str(
		response.get(
			"session_expires_at",
			""
		)
	)


	SaveGame.profile_configured = true

	SaveGame.save_game()


	print(
		"===== CUENTA REGISTRADA ====="
	)

	print(
		"Player ID: ",
		SaveGame.player_id
	)

	print(
		"Nickname: ",
		SaveGame.player_nickname
	)


	profile_completed.emit()


# ============================================================
# LOGIN
# ============================================================

func _on_login_pressed() -> void:

	login_status_label.text = ""

	var nickname := (
		login_nickname_input.text.strip_edges()
	)

	var password := (
		login_password_input.text
	)


	# --------------------------------------------------------
	# VALIDACIONES
	# --------------------------------------------------------

	if nickname.is_empty():

		login_status_label.text = (
			"Escribe tu nickname."
		)

		return


	if password.is_empty():

		login_status_label.text = (
			"Escribe tu contraseña."
		)

		return


	# --------------------------------------------------------
	# PETICIÓN
	# --------------------------------------------------------

	var data := {
		"nickname": nickname,
		"password": password
	}


	var body := JSON.stringify(data)

	var headers := PackedStringArray([
		"Content-Type: application/json"
	])


	login_button.disabled = true
	mode_button.disabled = true

	login_status_label.text = (
		"Iniciando sesión..."
	)


	print(
		"Iniciando sesión: ",
		nickname
	)


	var error := login_request.request(
		WORKER_URL + "/login",
		headers,
		HTTPClient.METHOD_POST,
		body
	)


	if error != OK:

		login_button.disabled = false
		mode_button.disabled = false

		login_status_label.text = (
			"No se pudo conectar con el servidor."
		)

		print(
			"No se pudo iniciar LOGIN: ",
			error
		)


# ============================================================
# ENTER EN CONTRASEÑA
# ============================================================

func _on_login_password_submitted(
	_text: String
) -> void:

	if login_button.disabled:
		return

	_on_login_pressed()


# ============================================================
# RESPUESTA DEL LOGIN
# ============================================================

func _on_login_request_completed(
	result: int,
	response_code: int,
	_headers: PackedStringArray,
	body: PackedByteArray
) -> void:

	login_button.disabled = false
	mode_button.disabled = false


	# --------------------------------------------------------
	# ERROR DE CONEXIÓN
	# --------------------------------------------------------

	if result != HTTPRequest.RESULT_SUCCESS:

		login_status_label.text = (
			"No se pudo conectar con el servidor."
		)

		print(
			"Error LOGIN: ",
			result
		)

		return


	var response_text := (
		body.get_string_from_utf8()
	)


	print("===== LOGIN RESPONSE =====")
	print("HTTP: ", response_code)
	print(response_text)


	# --------------------------------------------------------
	# JSON
	# --------------------------------------------------------

	var json := JSON.new()

	var parse_error := json.parse(
		response_text
	)


	if parse_error != OK:

		login_status_label.text = (
			"Respuesta inválida del servidor."
		)

		return


	var response = json.data


	if typeof(response) != TYPE_DICTIONARY:

		login_status_label.text = (
			"Respuesta inesperada del servidor."
		)

		return


	# --------------------------------------------------------
	# CREDENCIALES INCORRECTAS
	# --------------------------------------------------------

	if response_code == 401:

		login_status_label.text = (
			"Nickname o contraseña incorrectos."
		)

		return


	# --------------------------------------------------------
	# OTROS ERRORES
	# --------------------------------------------------------

	if (
		response_code < 200 or
		response_code >= 300
	):

		login_status_label.text = (
			"No se pudo iniciar sesión."
		)

		print(
			"Error del servidor LOGIN: ",
			response.get(
				"error",
				"unknown_error"
			)
		)

		return


	# --------------------------------------------------------
	# LOGIN CORRECTO
	# --------------------------------------------------------

	if response.get(
		"success",
		false
	) != true:

		login_status_label.text = (
			"El servidor no confirmó el inicio de sesión."
		)

		return


	var recovered_player_id := str(
		response.get(
			"player_id",
			""
		)
	)


	if recovered_player_id.is_empty():

		login_status_label.text = (
			"No se pudo recuperar el identificador de la cuenta."
		)

		return


	# ========================================================
	# AQUÍ OCURRE LA RECUPERACIÓN DE LA CUENTA
	# ========================================================

	SaveGame.player_id = recovered_player_id


	SaveGame.player_nickname = str(
		response.get(
			"nickname",
			""
		)
	)


	SaveGame.player_age_range = str(
		response.get(
			"age_range",
			""
		)
	)


	SaveGame.player_sex = str(
		response.get(
			"sex",
			""
		)
	)
	
	SaveGame.session_token = str(
		response.get(
			"session_token",
			""
		)
	)

	SaveGame.session_expires_at = str(
		response.get(
			"session_expires_at",
			""
		)
	)


	SaveGame.profile_configured = true

	SaveGame.save_game()


	print(
		"===== SESIÓN INICIADA ====="
	)

	print(
		"Player ID recuperado: ",
		SaveGame.player_id
	)

	print(
		"Nickname: ",
		SaveGame.player_nickname
	)


	login_password_input.clear()

	profile_completed.emit()


# ============================================================
# RANGOS DE EDAD
# ============================================================

func _setup_age_ranges() -> void:

	age_range_option.clear()

	age_range_option.add_item(
		tr(key + "age.instructions")
	)

	age_range_option.add_item(
		" < 18"
	)

	age_range_option.add_item(
		"18 - 24"
	)

	age_range_option.add_item(
		"25 - 34"
	)

	age_range_option.add_item(
		"35 - 44"
	)

	age_range_option.add_item(
		"45 - 54"
	)

	age_range_option.add_item(
		"55+"
	)

	age_range_option.select(0)


# ============================================================
# SEXO
# ============================================================

func _setup_sex_options() -> void:

	sex_option.clear()

	sex_option.add_item(
		tr(key + "sex.instructions")
	)

	sex_option.add_item(
		tr(key + "sex_male")
	)

	sex_option.add_item(
		tr(key + "sex_female")
	)

	sex_option.add_item(
		tr(key + "sex_other")
	)

	sex_option.select(0)
