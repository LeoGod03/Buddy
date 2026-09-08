extends Control

signal back_pressed

@onready var title: Label = %TitleLabel
@onready var music_toggle: CheckButton = %MusicToggle
@onready var music_label: Label = %MusicLabel
@onready var sound_toggle: CheckButton = %SoundToggle
@onready var sound_label: Label = %SoundLabel
@onready var back_button: Button = %BackButton
@onready var langauge_option: OptionButton = %LanguageOption
@onready var language_label: Label = %LanguageLabel
func _ready() -> void:

	music_toggle.button_pressed = SaveGame.music_enabled
	sound_toggle.button_pressed = SaveGame.sound_enabled

	music_toggle.toggled.connect(_on_music_toggled)
	sound_toggle.toggled.connect(_on_sound_toggled)

	back_button.pressed.connect(_on_back_pressed)
	
	langauge_option.selected = SaveGame.language
	_update_buttons()

func _update_buttons():
	title.text = tr("buttons.settings")
	sound_label.text = tr("settings.sound")
	music_label.text = tr("settings.music")
	language_label.text = tr("settings.language")
	back_button.text = tr("buttons.back")
	
func _on_music_toggled(value: bool) -> void:

	SaveGame.music_enabled = value
	SaveGame.save_game()
	MusicManager.refresh_music_state()
	
func _on_sound_toggled(value: bool) -> void:

	SaveGame.sound_enabled = value
	SaveGame.save_game()



func _on_back_pressed() -> void:

	back_pressed.emit()





func _on_music_toggle_item_selected(index: int) -> void:
	var locales := ["es", "en"]

	TranslationServer.set_locale(locales[index])
	SaveGame.language = index
	SaveGame.save_game()
	_update_buttons()
	
