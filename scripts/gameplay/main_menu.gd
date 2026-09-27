extends Control


signal play_pressed
signal settings_pressed
signal statistics_pressed

@onready var buddy: Buddy = %Buddy
@onready var dialogue_label: Label = %DialogueLabel
@onready var buttons_center: CenterContainer = %ButtonsCenter
@onready var play_button: Button = %PlayButton
@onready var settings_button: Button = %SettingsButton
@onready var versus_button: Button = %VersusButton
@onready var statistics_button: Button = %StatisticsButton
@onready var instruccion_label: Label = %Instruccion

@onready var blob_top_left: Control = %BlobTopLeft
@onready var blob_top_right: Control = %BlobTopRight
@onready var blob_bottom_left: Control = %BlobBottomLeft
@onready var blob_bottom_right: Control = %BlobBottomRight
@onready var version_label: Label = %VersionLabel
@onready var decorations: Array[Label] = [
	%Decoration1,
	%Decoration2,
	%Decoration3,
	%Decoration4
]

var intro_finished := false
var buttons_tween: Tween
var languages := ["es", "en"]

func _ready() -> void:
	SaveGame.load_game()
	TranslationServer.set_locale(languages[SaveGame.language])
	version_label.text = "v" + str(
		ProjectSettings.get_setting("application/config/version") + 
		"\nSOFTWARE PROTOTYPE LION GAME STUDIO 2026"
	)
	play_button.pressed.connect(_on_play_button_pressed)
	settings_button.pressed.connect(_on_settings_button_pressed)
	statistics_button.pressed.connect(_on_statistics_button_pressed)
	dialogue_label.text = _get_random_dialogue()

	buttons_center.visible = false
	instruccion_label.visible = true
	buddy.play_idle()
	_setup_play_button()
	_setup_secondary_button(statistics_button)
	_setup_online_button(versus_button)
	_setup_settings_button()
	_setup_background()
	_animate_background()
	_animate_decorations()
	MusicManager.play_menu()
	
	instruccion_label.text = tr("buddy.initial.screen")
	


func _input(event: InputEvent) -> void:
	if intro_finished:
		return

	if event is InputEventScreenTouch and event.pressed:
		_show_menu_buttons()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton and event.pressed:
		_show_menu_buttons()
		get_viewport().set_input_as_handled()

func _show_menu_buttons() -> void:
	if intro_finished:
		return

	intro_finished = true

	if buttons_tween != null:
		buttons_tween.kill()

	buttons_center.visible = true
	instruccion_label.visible = false
	buttons_center.modulate.a = 0.0

	var buttons := buttons_center.get_node("Buttons") as Control

	buttons.pivot_offset = buttons.size / 2.0
	buttons.scale = Vector2(0.9, 0.9)

	buttons_tween = create_tween()
	buttons_tween.set_parallel(true)

	buttons_tween.tween_property(
		buttons_center,
		"modulate:a",
		1.0,
		0.25
	)

	buttons_tween.tween_property(
		buttons,
		"scale",
		Vector2.ONE,
		0.3
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _get_random_dialogue() -> String:

	if SaveGame.games_played == 0:
		return tr("buddy.first_game")

	if SaveGame.games_played < 5:
		return [
			tr("buddy.early.1"),
			tr("buddy.early.2"),
			tr("buddy.early.3")
		].pick_random()

	if SaveGame.games_played < 20:
		return [
			tr("buddy.learning.1"),
			tr("buddy.learning.2"),
			tr("buddy.learning.3")
		].pick_random()

	return [
		tr("buddy.familiar.1"),
		tr("buddy.familiar.2"),
		tr("buddy.familiar.3")
	].pick_random()


func _on_play_button_pressed() -> void:
	_animate_button_press(play_button)

	await get_tree().create_timer(0.12).timeout

	print("PlayButton presionado")
	play_pressed.emit()


func _on_settings_button_pressed() -> void:
	settings_pressed.emit()


func _on_statistics_button_pressed() -> void:
	statistics_pressed.emit()

func _setup_background() -> void:
	_setup_blob(
		blob_top_left,
		Color("#26345C")
	)

	_setup_blob(
		blob_top_right,
		Color("#34265C")
	)

	_setup_blob(
		blob_bottom_left,
		Color("#1F4050")
	)

	_setup_blob(
		blob_bottom_right,
		Color("#44305C")
	)
	
	version_label.add_theme_color_override(
		"font_color",
		Color("#A9A7D8")
	)

	version_label.add_theme_color_override(
		"font_shadow_color",
		Color("#0B0D1C")
	)

	version_label.add_theme_constant_override(
		"shadow_offset_x",
		2
	)

	version_label.add_theme_constant_override(
		"shadow_offset_y",
		2
	)

	version_label.add_theme_font_size_override(
		"font_size",
		25
	)

func _animate_background() -> void:
	_animate_blob(
		blob_top_left,
		Vector2(25, 15),
		3.5
	)

	_animate_blob(
		blob_top_right,
		Vector2(-20, 25),
		4.2
	)

	_animate_blob(
		blob_bottom_left,
		Vector2(20, -20),
		3.8
	)

	_animate_blob(
		blob_bottom_right,
		Vector2(-25, -15),
		4.5
	)
	
func _animate_blob(
	blob: Control,
	offset: Vector2,
	duration: float
) -> void:

	var original_position := blob.position

	var tween := create_tween()
	tween.set_loops()

	tween.tween_property(
		blob,
		"position",
		original_position + offset,
		duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(
		blob,
		"position",
		original_position,
		duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _setup_blob(
	blob: Panel,
	color: Color
) -> void:

	var style := StyleBoxFlat.new()

	color.a = 0.45
	style.bg_color = color

	style.corner_radius_top_left = 250
	style.corner_radius_top_right = 250
	style.corner_radius_bottom_left = 250
	style.corner_radius_bottom_right = 250

	blob.add_theme_stylebox_override(
		"panel",
		style
	)

func _animate_decorations() -> void:
	for i in range(decorations.size()):
		var decoration := decorations[i]

		var original_position := decoration.position
		var offset := Vector2(
			randf_range(-7.0, 7.0),
			randf_range(-10.0, 10.0)
		)

		var duration := randf_range(1.0, 3.0)

		var tween := create_tween()
		tween.set_loops()

		tween.tween_property(
			decoration,
			"position",
			original_position + offset,
			duration
		).set_trans(Tween.TRANS_SINE).set_ease(
			Tween.EASE_IN_OUT
		)

		tween.tween_property(
			decoration,
			"position",
			original_position,
			duration
		).set_trans(Tween.TRANS_SINE).set_ease(
			Tween.EASE_IN_OUT
		)

		await get_tree().create_timer(
			randf_range(0.1, 0.3)
		).timeout

func _setup_buttons() -> void:
	_setup_play_button()
	_setup_secondary_button(settings_button)
	
func _setup_play_button() -> void:
	var normal := StyleBoxFlat.new()

	normal.bg_color = Color("#5B7CFF")

	normal.corner_radius_top_left = 24
	normal.corner_radius_top_right = 24
	normal.corner_radius_bottom_left = 24
	normal.corner_radius_bottom_right = 24

	normal.content_margin_left = 30
	normal.content_margin_right = 30
	normal.content_margin_top = 18
	normal.content_margin_bottom = 18

	normal.shadow_color = Color(0, 0, 0, 0.25)
	normal.shadow_size = 8
	normal.shadow_offset = Vector2(0, 5)

	play_button.add_theme_stylebox_override(
		"normal",
		normal
	)
	
	play_button.add_theme_color_override(
		"font_color",
		Color("#FFFFFF")
	)

	play_button.add_theme_color_override(
		"font_hover_color",
		Color("#FFFFFF")
	)

	play_button.add_theme_color_override(
		"font_pressed_color",
		Color("#FFFFFF")
	)

	play_button.add_theme_color_override(
		"font_focus_color",
		Color("#FFFFFF")
	)

	play_button.add_theme_color_override(
		"font_disabled_color",
		Color("#AAAAAA")
	)

	play_button.add_theme_font_size_override(
		"font_size",
		64
	)
	play_button.text = tr("buttons.play")

func _setup_online_button(button: Button) -> void:
	var normal := StyleBoxFlat.new()

	normal.bg_color = Color("#EF476F")

	normal.corner_radius_top_left = 20
	normal.corner_radius_top_right = 20
	normal.corner_radius_bottom_left = 20
	normal.corner_radius_bottom_right = 20

	normal.content_margin_left = 25
	normal.content_margin_right = 25
	normal.content_margin_top = 14
	normal.content_margin_bottom = 14

	normal.shadow_color = Color(0, 0, 0, 0.22)
	normal.shadow_size = 7
	normal.shadow_offset = Vector2(0, 4)

	button.add_theme_stylebox_override(
		"normal",
		normal
	)

	var hover := normal.duplicate()
	hover.bg_color = Color("#F35F83")
	hover.shadow_size = 8
	hover.shadow_offset = Vector2(0, 5)

	button.add_theme_stylebox_override(
		"hover",
		hover
	)

	var pressed := normal.duplicate()
	pressed.bg_color = Color("#D9365D")
	pressed.shadow_size = 2
	pressed.shadow_offset = Vector2(0, 2)

	button.add_theme_stylebox_override(
		"pressed",
		pressed
	)

	button.add_theme_color_override(
		"font_color",
		Color("#FFFFFF")
	)

	button.add_theme_color_override(
		"font_hover_color",
		Color("#FFFFFF")
	)

	button.add_theme_color_override(
		"font_pressed_color",
		Color("#FFFFFF")
	)

	button.add_theme_color_override(
		"font_focus_color",
		Color("#FFFFFF")
	)

	button.add_theme_font_size_override(
		"font_size",
		56
	)
	
	button.text = tr("buttons.versus")

func _setup_secondary_button(button: Button) -> void:
	var normal := StyleBoxFlat.new()

	normal.bg_color = Color("#2EBD85")

	normal.corner_radius_top_left = 20
	normal.corner_radius_top_right = 20
	normal.corner_radius_bottom_left = 20
	normal.corner_radius_bottom_right = 20

	normal.content_margin_left = 25
	normal.content_margin_right = 25
	normal.content_margin_top = 14
	normal.content_margin_bottom = 14

	normal.shadow_color = Color(0, 0, 0, 0.20)
	normal.shadow_size = 6
	normal.shadow_offset = Vector2(0, 4)

	button.add_theme_stylebox_override(
		"normal",
		normal
	)

	var hover := normal.duplicate()
	hover.bg_color = Color("#3DCC98")

	button.add_theme_stylebox_override(
		"hover",
		hover
	)

	var pressed := normal.duplicate()
	pressed.bg_color = Color("#24966A")
	pressed.shadow_size = 2
	pressed.shadow_offset = Vector2(0, 2)

	button.add_theme_stylebox_override(
		"pressed",
		pressed
	)
	
	button.add_theme_color_override(
		"font_color",
		Color("#FFFFFF")
	)

	button.add_theme_color_override(
		"font_hover_color",
		Color("#FFFFFF")
	)

	button.add_theme_color_override(
		"font_pressed_color",
		Color("#FFFFFF")
	)

	button.add_theme_color_override(
		"font_focus_color",
		Color("#FFFFFF")
	)

	button.add_theme_font_size_override(
		"font_size",
		56
	)
	
	button.text = tr("buttons.stadistics")
	
func _setup_settings_button() -> void:
	var normal := StyleBoxFlat.new()

	normal.bg_color = Color("#7667C7")

	normal.corner_radius_top_left = 18
	normal.corner_radius_top_right = 18
	normal.corner_radius_bottom_left = 18
	normal.corner_radius_bottom_right = 18

	normal.content_margin_left = 22
	normal.content_margin_right = 22
	normal.content_margin_top = 12
	normal.content_margin_bottom = 12

	normal.shadow_color = Color(0, 0, 0, 0.18)
	normal.shadow_size = 5
	normal.shadow_offset = Vector2(0, 3)

	settings_button.add_theme_stylebox_override(
		"normal",
		normal
	)

	var hover := normal.duplicate()
	hover.bg_color = Color("#8879D8")

	settings_button.add_theme_stylebox_override(
		"hover",
		hover
	)

	var pressed := normal.duplicate()
	pressed.bg_color = Color("#5E51A5")
	pressed.shadow_size = 2
	pressed.shadow_offset = Vector2(0, 2)

	settings_button.add_theme_stylebox_override(
		"pressed",
		pressed
	)
	
	settings_button.add_theme_color_override(
		"font_color",
		Color("#FFFFFF")
	)

	settings_button.add_theme_color_override(
		"font_hover_color",
		Color("#FFFFFF")
	)

	settings_button.add_theme_color_override(
		"font_pressed_color",
		Color("#FFFFFF")
	)

	settings_button.add_theme_color_override(
		"font_focus_color",
		Color("#FFFFFF")
	)

	settings_button.add_theme_font_size_override(
		"font_size",
		50
	)
	settings_button.text = tr("buttons.settings")
	
func _animate_button_press(button: Button) -> void:
	var tween := create_tween()

	button.pivot_offset = button.size / 2.0

	tween.tween_property(
		button,
		"scale",
		Vector2(0.94, 0.94),
		0.07
	)

	tween.tween_property(
		button,
		"scale",
		Vector2.ONE,
		0.12
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)

func _on_online_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://scenes/online_lobby.tscn"
	)
