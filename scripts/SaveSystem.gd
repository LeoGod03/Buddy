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

var music_enabled := true
var sound_enabled := true
var last_buddy_analysis: String = ""
var last_buddy_analysis_keys: Array[String] = []

func save_game() -> void:

	var data := {
		"best_score": best_score,
		"best_streak": best_streak,
		"games_played": games_played,
		"music_enabled": music_enabled,
		"sound_enabled": sound_enabled,
		"last_buddy_analysis": last_buddy_analysis,
		"last_buddy_analysis_keys": last_buddy_analysis_keys,
		"language": language,
		"profile_configured": profile_configured,
		"player_nickname": player_nickname,
		"player_age_range": player_age_range,
		"player_sex": player_sex,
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
	print("===== LOAD =====")
	print(FileAccess.file_exists(SAVE_PATH))
	
	if !FileAccess.file_exists(SAVE_PATH):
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
