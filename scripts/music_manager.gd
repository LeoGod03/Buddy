extends Node

const FADE_TIME := 0.4
const MUSIC_VOLUME := -5.0
@onready var player: AudioStreamPlayer = $AudioStreamPlayer

@export var menu_music: AudioStream
@export var gameplay_music: AudioStream

var current_music: AudioStream = null


func play_menu() -> void:
	_play_music(menu_music)


func play_game() -> void:
	_play_music(gameplay_music)


func stop_music() -> void:
	player.stop()


func _play_music(stream: AudioStream) -> void:
	
	if !SaveGame.music_enabled:
		player.stop()
		return

	if stream == current_music:
		return

	current_music = stream
	if player.playing:

		var fade_out := create_tween()

		fade_out.tween_property(
			player,
			"volume_db",
			-40,
			FADE_TIME
		)

		await fade_out.finished

	player.stop()

	player.stream = stream
	player.volume_db = -40
	player.play()

	var fade_in := create_tween()

	fade_in.tween_property(
		player,
		"volume_db",
		MUSIC_VOLUME,
		FADE_TIME
	)

func refresh_music_state() -> void:

	if SaveGame.music_enabled:

		if current_music != null and !player.playing:
			player.stream = current_music
			player.volume_db = MUSIC_VOLUME
			player.play()

	else:
		player.stop()
