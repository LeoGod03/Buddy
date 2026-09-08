extends Node

const SOUND_VOLUME := -6.0

func play(player: AudioStreamPlayer) -> void:

	if !SaveGame.sound_enabled:
		return

	if player == null:
		return

	player.volume_db = SOUND_VOLUME
	player.play()
