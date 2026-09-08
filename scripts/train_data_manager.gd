extends Node
class_name TrainingDataManager


const TRAINING_PATH := "user://training_data/"

# URL de tu servidor.
# Por ahora dejamos una dirección de ejemplo.
const SERVER_URL := "https://TU_SERVIDOR.com/api/matches"


var current_match: Dictionary = {}
var current_match_id: String = ""


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(TRAINING_PATH)
	)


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

	print(
		"Entrenamiento: ronda registrada -> ",
		current_match["rounds"].size()
	)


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
# ID DE PARTIDA
# ============================================================

func _generate_match_id() -> String:

	return (
		str(Time.get_unix_time_from_system())
		+ "_"
		+ str(randi())
	)
