extends Node



var voice_id: String = ""


func _ready() -> void:
	update_voice()


func update_voice() -> void:
	var locale := TranslationServer.get_locale()

	# Nos quedamos solamente con el idioma.
	# Ejemplo: es-MX -> es
	var language := locale.split("_")[0].split("-")[0]

	var voices := DisplayServer.tts_get_voices_for_language(language)

	if voices.is_empty():
		voice_id = ""
		print("No se encontró una voz TTS para: ", language)
		return

	voice_id = voices[0]

	print("Voz de Buddy: ", voice_id)


func speak(text: String) -> void:
	if text.is_empty():
		return

	if voice_id.is_empty():
		return
		
	if !SaveGame.sound_enabled:
		return

	DisplayServer.tts_speak(
		text,
		voice_id,
		35,    # volumen
		1.0,   # pitch
		1.0,   # velocidad
		0,
		true
	)


func stop() -> void:
	DisplayServer.tts_stop()
