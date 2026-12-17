extends Node
class_name SaveSystem

const SAVE_PATH := "user://save.json"

var best_score := 0
var best_streak := 0
var games_played := 0
var language := 0
var profile_configured: bool = false

var player_nickname: String = ""
var player_age_range: String = ""
var player_sex: String = ""
var player_id: String = ""

var music_enabled := true
var sound_enabled := true
var last_buddy_analysis: String = ""
var last_buddy_analysis_keys: Array[String] = []


var session_token: String = ""
var session_expires_at: String = ""

func save_game() -> void:

	var data := {
		"best_score": best_score,
		"best_streak": best_streak,
		"games_played": games_played,
		"language": language,

		"music_enabled": music_enabled,
		"sound_enabled": sound_enabled,

		"last_buddy_analysis": last_buddy_analysis,
		"last_buddy_analysis_keys": last_buddy_analysis_keys,

		"player_id": player_id,
		"player_nickname": player_nickname,
		"player_age_range": player_age_range,
		"player_sex": player_sex,
		"profile_configured": profile_configured,

		"session_token": session_token,
		"session_expires_at": session_expires_at
	}

	var file := FileAccess.open(
		SAVE_PATH,
		FileAccess.WRITE
	)

	if file == null:
		push_error("No se pudo guardar la partida.")
		return

	file.store_string(
		JSON.stringify(data)
	)

	file.close()
	print("===== SAVE =====")
	print(data)
	print("Ruta: ", ProjectSettings.globalize_path(SAVE_PATH))
	
func load_game() -> void:

	
	if !FileAccess.file_exists(SAVE_PATH):
		player_id = _generate_player_id()
		save_game()

		print("Nuevo Player ID: ", player_id)
		return
		


	var file := FileAccess.open(
		SAVE_PATH,
		FileAccess.READ
	)

	if file == null:
		push_error("No se pudo abrir el archivo de guardado.")
		return

	var json := JSON.new()

	var error := json.parse(
		file.get_as_text()
	)

	file.close()

	if error != OK:
		push_error("Archivo de guardado inválido.")
		return

	var data: Dictionary = json.data
	
	print(data)

	best_score = data.get("best_score", 0)
	best_streak = data.get("best_streak", 0)
	games_played = data.get("games_played", 0)

	music_enabled = data.get("music_enabled", true)
	sound_enabled = data.get("sound_enabled", true)
	
	last_buddy_analysis = data.get(
		"last_buddy_analysis",
		"Buddy todavía no sabe nada sobre ti."
	)
	last_buddy_analysis_keys.clear()

	var saved_keys: Array = data.get(
		"last_buddy_analysis_keys",
		[]
	)

	for key in saved_keys:
		last_buddy_analysis_keys.append(str(key))
	
	language = data.get("language", 0)
	profile_configured = data.get("profile_configured", false)
	
	player_nickname = data.get(
		"player_nickname",
		""
	)

	player_age_range = data.get(
		"player_age_range",
		""
	)

	player_sex = data.get(
		"player_sex",
		"")
		
	player_id = data.get(
		"player_id",
		""
	)
	session_token = str(
		data.get(
			"session_token",
			""
		)
	)

	session_expires_at = str(
		data.get(
			"session_expires_at",
			""
		)
	)

	if player_id.is_empty():
		player_id = _generate_player_id()
		save_game()

	print("Player ID: ", player_id)

func _generate_player_id() -> String:
	var crypto := Crypto.new()
	var bytes := crypto.generate_random_bytes(16)

	# UUID v4
	bytes[6] = (bytes[6] & 0x0F) | 0x40
	bytes[8] = (bytes[8] & 0x3F) | 0x80

	return (
		"%02x%02x%02x%02x-" +
		"%02x%02x-" +
		"%02x%02x-" +
		"%02x%02x-" +
		"%02x%02x%02x%02x%02x%02x"
	) % [
		bytes[0], bytes[1], bytes[2], bytes[3],
		bytes[4], bytes[5],
		bytes[6], bytes[7],
		bytes[8], bytes[9],
		bytes[10], bytes[11], bytes[12],
		bytes[13], bytes[14], bytes[15]
	]
