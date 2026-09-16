extends Control

signal profile_completed


@onready var nickname_input: LineEdit = %NickNameInput
@onready var age_range_option: OptionButton = %AgeRangeOption
@onready var continue_button: Button = %ContinueButton
@onready var sex_option: OptionButton = %SexOption
@onready var register_request: HTTPRequest = $RegisterRequest
@onready var nickname_status_label: Label = %NicknameStatusLabel

# IMPORTANTE:
# Sustituye esta URL por la URL real de tu Worker.
const WORKER_URL := "https://buddy-training-api.leo-0303102001.workers.dev"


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


# Guardamos temporalmente los datos mientras
# esperamos la respuesta del servidor.
var pending_nickname: String = ""
var pending_age_range: String = ""
var pending_sex: String = ""


func _ready() -> void:
	_setup_age_ranges()
	_setup_sex_options()

	continue_button.pressed.connect(
		_on_continue_pressed
	)

	register_request.request_completed.connect(
		_on_register_request_completed
	)


func _on_continue_pressed() -> void:
	nickname_status_label.text = ""
	var nickname := nickname_input.text.strip_edges()

	# ==========================================
	# VALIDACIONES LOCALES
	# ==========================================

	if nickname.is_empty():
		nickname_status_label.text = "Escribe un nickname."
		return

	if nickname.length() < 3:
		nickname_status_label.text = "El nickname debe tener al menos 3 caracteres."
		return

	if nickname.length() > 20:
		nickname_status_label.text = "El nickname no puede tener más de 20 caracteres."
		return

	if age_range_option.selected == 0:
		print("Debes seleccionar un rango de edad.")
		return

	if sex_option.selected == 0:
		print("Debes seleccionar una opción de sexo.")
		return


	var age_range := AGE_RANGE_VALUES[
		age_range_option.selected
	]

	var sex := SEX_VALUES[
		sex_option.selected
	]


	# ==========================================
	# GUARDAR TEMPORALMENTE
	# ==========================================

	pending_nickname = nickname
	pending_age_range = age_range
	pending_sex = sex


	# ==========================================
	# PETICIÓN AL SERVIDOR
	# ==========================================

	var data := {
		"player_id": SaveGame.player_id,
		"nickname": nickname
	}

	var body := JSON.stringify(data)

	var headers := PackedStringArray([
		"Content-Type: application/json"
	])


	continue_button.disabled = true

	print("Registrando nickname...")
	print(data)


	var error := register_request.request(
		WORKER_URL + "/register-user",
		headers,
		HTTPClient.METHOD_POST,
		body
	)


	if error != OK:
		continue_button.disabled = false

		print(
			"No se pudo iniciar la petición: ",
			error
		)


func _on_register_request_completed(
	result: int,
	response_code: int,
	headers: PackedStringArray,
	body: PackedByteArray
) -> void:

	continue_button.disabled = false


	# ==========================================
	# ERROR DE CONEXIÓN
	# ==========================================

	if result != HTTPRequest.RESULT_SUCCESS:
		nickname_status_label.text = "No se pudo conectar con el servidor."
		print("Error de conexión con el servidor: ", result)
		return


	var response_text := body.get_string_from_utf8()

	print("===== REGISTER RESPONSE =====")
	print("HTTP: ", response_code)
	print(response_text)


	# ==========================================
	# CONVERTIR RESPUESTA JSON
	# ==========================================

	var json := JSON.new()

	var parse_error := json.parse(
		response_text
	)


	if parse_error != OK:
		print("Respuesta inválida del servidor.")
		return


	var response = json.data

	if typeof(response) != TYPE_DICTIONARY:
		print("Respuesta inesperada del servidor.")
		return


	# ==========================================
	# NICKNAME OCUPADO
	# ==========================================

	if response_code == 409:
		if response.get("error", "") == "nickname_taken":
			nickname_status_label.text = "Ese nickname ya está en uso."
		return


	# ==========================================
	# OTRO ERROR DEL SERVIDOR
	# ==========================================

	if response_code < 200 or response_code >= 300:
		nickname_status_label.text = "No se pudo registrar el perfil."

		print(
			"Error del servidor: ",
			response.get("error", "unknown_error")
		)
		return


	# ==========================================
	# REGISTRO CORRECTO
	# ==========================================

	if response.get("success", false) != true:
		print("El servidor no confirmó el registro.")
		return


	# IMPORTANTE:
	# Utilizamos el nickname devuelto por el servidor.

	SaveGame.player_nickname = str(
		response.get(
			"nickname",
			pending_nickname
		)
	)

	SaveGame.player_age_range = pending_age_range
	SaveGame.player_sex = pending_sex

	SaveGame.profile_configured = true

	SaveGame.save_game()


	print("===== PERFIL REGISTRADO =====")
	print("Player ID: ", SaveGame.player_id)
	print(
		"Nickname: ",
		SaveGame.player_nickname
	)


	profile_completed.emit()


func _setup_age_ranges() -> void:
	age_range_option.clear()

	age_range_option.add_item(
		"Selecciona tu rango"
	)
	age_range_option.add_item("Menor de 18")
	age_range_option.add_item("18 - 24")
	age_range_option.add_item("25 - 34")
	age_range_option.add_item("35 - 44")
	age_range_option.add_item("45 - 54")
	age_range_option.add_item("55+")

	age_range_option.select(0)


func _setup_sex_options() -> void:
	sex_option.clear()

	sex_option.add_item(
		"Selecciona una opción"
	)
	sex_option.add_item("Masculino")
	sex_option.add_item("Femenino")
	sex_option.add_item(
		"Prefiero no decirlo"
	)

	sex_option.select(0)
