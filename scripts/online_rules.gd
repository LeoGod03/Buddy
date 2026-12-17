extends Control


# ============================================================
# NODOS
# ============================================================

@onready var title_label: Label = %TitleLabel
@onready var subtitle_label: Label = %SubtitleLabel

@onready var rule_card: PanelContainer = %RuleCard

@onready var rule_image: TextureRect = %RuleImage
@onready var rule_title: Label = %RuleTitle
@onready var rule_description: Label = %RuleDescription

@onready var page_label: Label = %PageLabel
@onready var page_dots: HBoxContainer = %PageDots

@onready var waiting_label: Label = %WaitingLabel

@onready var previous_button: Button = %PreviousButton
@onready var skip_button: Button = %SkipButton
@onready var next_button: Button = %NextButton


# ============================================================
# ESTADO
# ============================================================

var current_page: int = 0
var player_ready: bool = false
var leaving_for_game: bool = false

var page_tween: Tween
var ready_tween: Tween


# ============================================================
# REGLAS
# ============================================================

var rules: Array[Dictionary] = [
	{
		"title": "Sigue la instrucción",
		"description":
			"Selecciona la criatura que cumple "
			+ "con la instrucción.",
		"image": preload(
			"res://assets/tuto1.png"
		)
	},
	{
		"title": "¡Cuidado!",
		"description":
			"Algunas instrucciones pueden pedirte "
			+ "que NO selecciones una característica.",
		"image": preload(
			"res://assets/tuto2.png"
		)
	},
	{
		"title": "Sé rápido",
		"description":
			"Las respuestas correctas y rápidas "
			+ "obtienen más puntos.",
		"image": preload(
			"res://assets/tuto3.png"
		)
	},
	{
		"title": "Supera a los demás",
		"description":
			"Después de cada ronda podrás comparar "
			+ "tu puntuación con los demás jugadores.",
		"image": preload(
			"res://assets/tuto4.png"
		)
	}
]


# ============================================================
# READY
# ============================================================

func _ready() -> void:

	if not previous_button.pressed.is_connected(
		_on_previous_pressed
	):
		previous_button.pressed.connect(
			_on_previous_pressed
		)


	if not next_button.pressed.is_connected(
		_on_next_pressed
	):
		next_button.pressed.connect(
			_on_next_pressed
		)


	if not skip_button.pressed.is_connected(
		_on_skip_pressed
	):
		skip_button.pressed.connect(
			_on_skip_pressed
		)


	if not OnlineManager.server_message.is_connected(
		_on_server_message
	):
		OnlineManager.server_message.connect(
			_on_server_message
		)


	title_label.text = "BUDDY ONLINE"

	subtitle_label.text = (
		"Antes de empezar..."
	)

	waiting_label.text = ""

	_create_page_dots()

	_show_page(
		false
	)

	_play_intro_animation()


# ============================================================
# MOSTRAR PÁGINA
# ============================================================

func _show_page(
	animate: bool = true
) -> void:

	if current_page < 0:
		return

	if current_page >= rules.size():
		return


	var rule: Dictionary = (
		rules[current_page]
	)


	rule_title.text = str(
		rule.get(
			"title",
			""
		)
	)


	rule_description.text = str(
		rule.get(
			"description",
			""
		)
	)
	rule_image.texture = rule.get(
		"image",
		null
	)


	page_label.text = (
		"%d / %d"
		% [
			current_page + 1,
			rules.size()
		]
	)


	previous_button.disabled = (
		current_page == 0
	)


	if current_page == rules.size() - 1:

		next_button.text = "¡LISTO!"

	else:

		next_button.text = "SIGUIENTE"


	_update_page_dots()


	if animate:
		_play_page_animation()


# ============================================================
# PUNTOS DE PÁGINA
# ============================================================

func _create_page_dots() -> void:

	for child in page_dots.get_children():
		child.queue_free()


	for index in range(rules.size()):

		var dot := Label.new()

		dot.text = "●"

		dot.horizontal_alignment = (
			HORIZONTAL_ALIGNMENT_CENTER
		)

		dot.add_theme_font_size_override(
			"font_size",
			14
		)

		page_dots.add_child(
			dot
		)


func _update_page_dots() -> void:

	var dots := (
		page_dots.get_children()
	)


	for index in range(dots.size()):

		var dot := dots[index] as Label

		if dot == null:
			continue


		if index == current_page:

			dot.modulate = Color(
				1.0,
				1.0,
				1.0,
				1.0
			)

			dot.scale = Vector2(
				1.2,
				1.2
			)

		else:

			dot.modulate = Color(
				1.0,
				1.0,
				1.0,
				0.3
			)

			dot.scale = Vector2.ONE


# ============================================================
# ANTERIOR
# ============================================================

func _on_previous_pressed() -> void:

	if player_ready:
		return


	if current_page <= 0:
		return


	current_page -= 1

	_show_page()


# ============================================================
# SIGUIENTE
# ============================================================

func _on_next_pressed() -> void:

	if player_ready:
		return


	if current_page < rules.size() - 1:

		current_page += 1

		_show_page()

		return


	_finish_rules()


# ============================================================
# OMITIR
# ============================================================

func _on_skip_pressed() -> void:

	if player_ready:
		return

	_finish_rules()


# ============================================================
# JUGADOR LISTO
# ============================================================

func _finish_rules() -> void:

	if player_ready:
		return


	player_ready = true


	previous_button.disabled = true
	next_button.disabled = true
	skip_button.disabled = true


	subtitle_label.text = (
		"¡Preparado para jugar!"
	)


	rule_title.text = (
		"✓ ¡ESTÁS LISTO!"
	)


	rule_description.text = (
		"Esperando a que los demás "
		+ "jugadores terminen..."
	)


	waiting_label.text = (
		"Esperando jugadores..."
	)


	page_label.text = ""

	page_dots.hide()


	_play_ready_animation()


	OnlineManager.send_player_ready()


# ============================================================
# MENSAJES DEL SERVIDOR
# ============================================================

func _on_server_message(
	data: Dictionary
) -> void:

	var message_type := str(
		data.get(
			"type",
			""
		)
	)


	match message_type:


		# ----------------------------------------------------
		# ESTADO DE JUGADORES LISTOS
		# ----------------------------------------------------

		"PLAYER_READY_STATUS":

			var ready_count := int(
				data.get(
					"ready_players",
					0
				)
			)


			var expected_count := int(
				data.get(
					"expected_players",
					0
				)
			)


			waiting_label.text = (
				"%d / %d JUGADORES LISTOS"
				% [
					ready_count,
					expected_count
				]
			)


		# ----------------------------------------------------
		# TODOS LISTOS
		# ----------------------------------------------------

		"ALL_PLAYERS_READY":

			if leaving_for_game:
				return


			leaving_for_game = true


			print(
				"OnlineRules: todos "
				+ "los jugadores listos."
			)


			await _play_all_ready_animation()


			get_tree().change_scene_to_file(
				"res://scenes/online_game.tscn"
			)


# ============================================================
# ANIMACIÓN INICIAL
# ============================================================

func _play_intro_animation() -> void:

	rule_card.modulate.a = 0.0
	rule_card.scale = Vector2(
		0.92,
		0.92
	)

	rule_card.pivot_offset = (
		rule_card.size / 2.0
	)


	var tween := create_tween()

	tween.set_parallel(
		true
	)


	tween.tween_property(
		rule_card,
		"modulate:a",
		1.0,
		0.25
	)


	tween.tween_property(
		rule_card,
		"scale",
		Vector2.ONE,
		0.35
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)


# ============================================================
# ANIMACIÓN CAMBIO DE PÁGINA
# ============================================================

func _play_page_animation() -> void:

	if page_tween != null:
		page_tween.kill()

	rule_image.modulate.a = 0.0
	rule_image.scale = Vector2(0.94, 0.94)
	rule_image.pivot_offset = rule_image.size / 2.0
	
	
	rule_title.modulate.a = 0.0
	rule_description.modulate.a = 0.0

	rule_title.position.x = 12.0
	rule_description.position.x = 12.0


	page_tween = create_tween()

	page_tween.set_parallel(
		true
	)


	page_tween.tween_property(
		rule_title,
		"modulate:a",
		1.0,
		0.18
	)


	page_tween.tween_property(
		rule_description,
		"modulate:a",
		1.0,
		0.22
	)


	page_tween.tween_property(
		rule_title,
		"position:x",
		0.0,
		0.22
	).set_trans(
		Tween.TRANS_QUAD
	).set_ease(
		Tween.EASE_OUT
	)


	page_tween.tween_property(
		rule_description,
		"position:x",
		0.0,
		0.25
	).set_trans(
		Tween.TRANS_QUAD
	).set_ease(
		Tween.EASE_OUT
	)
	
	page_tween.tween_property(
		rule_image,
		"modulate:a",
		1.0,
		0.2
	)

	page_tween.tween_property(
		rule_image,
		"scale",
		Vector2.ONE,
		0.25
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)


# ============================================================
# ANIMACIÓN LISTO
# ============================================================

func _play_ready_animation() -> void:

	if ready_tween != null:
		ready_tween.kill()


	rule_title.scale = Vector2.ONE

	rule_title.pivot_offset = (
		rule_title.size / 2.0
	)


	ready_tween = create_tween()


	ready_tween.tween_property(
		rule_title,
		"scale",
		Vector2(
			1.15,
			1.15
		),
		0.15
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)


	ready_tween.tween_property(
		rule_title,
		"scale",
		Vector2.ONE,
		0.2
	)


# ============================================================
# TODOS LISTOS
# ============================================================

func _play_all_ready_animation() -> void:

	rule_title.text = (
		"¡TODOS LISTOS!"
	)

	rule_description.text = (
		"¡A jugar!"
	)

	waiting_label.text = ""

	subtitle_label.text = (
		"¡La partida comienza!"
	)


	var tween := create_tween()


	tween.tween_property(
		rule_card,
		"scale",
		Vector2(
			1.05,
			1.05
		),
		0.16
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)


	tween.tween_property(
		rule_card,
		"scale",
		Vector2.ONE,
		0.18
	)


	await tween.finished


	await get_tree().create_timer(
		0.45
	).timeout
