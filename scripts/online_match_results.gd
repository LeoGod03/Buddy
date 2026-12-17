extends Control


# ============================================================
# NODOS
# ============================================================

@onready var title_label: Label = %TitleLabel
@onready var subtitle_label: Label = %SubtitleLabel

@onready var result_card: PanelContainer = %ResultCard

@onready var result_label: Label = %ResultLabel
@onready var position_label: Label = %PositionLabel
@onready var score_label: Label = %ScoreLabel
@onready var rounds_label: Label = %RoundsLabel

@onready var ranking_container: VBoxContainer = %RankingContainer

@onready var rematch_status_label: Label = %RematchStatusLabel

@onready var play_again_button: Button = %PlayAgainButton
@onready var menu_button: Button = %MenuButton


var leaving_scene: bool = false


# ============================================================
# READY
# ============================================================

func _ready() -> void:

	if not menu_button.pressed.is_connected(
		_on_menu_pressed
	):
		menu_button.pressed.connect(
			_on_menu_pressed
		)


	if not play_again_button.pressed.is_connected(
		_on_play_again_pressed
	):
		play_again_button.pressed.connect(
			_on_play_again_pressed
		)


	if not OnlineManager.rematch_status_received.is_connected(
		_on_rematch_status_received
	):
		OnlineManager.rematch_status_received.connect(
			_on_rematch_status_received
		)


	if not OnlineManager.rematch_started.is_connected(
		_on_rematch_started
	):
		OnlineManager.rematch_started.connect(
			_on_rematch_started
		)


	title_label.text = "BUDDY ONLINE"
	subtitle_label.text = "RESULTADOS FINALES"

	rematch_status_label.text = ""

	_show_results()

	await get_tree().process_frame

	_play_intro_animation()


# ============================================================
# MOSTRAR RESULTADOS
# ============================================================

func _show_results() -> void:

	var data: Dictionary = (
		OnlineManager.last_match_results
	)


	var ranking: Array = data.get(
		"ranking",
		[]
	)


	if ranking.is_empty():

		result_label.text = (
			"No hay resultados."
		)

		position_label.text = ""
		score_label.text = ""
		rounds_label.text = ""

		return


	# ========================================================
	# LIMPIAR RANKING
	# ========================================================

	for child in ranking_container.get_children():
		child.queue_free()


	# ========================================================
	# BUSCAR NUESTRO RESULTADO
	# ========================================================

	var my_entry: Dictionary = {}


	for raw_entry in ranking:

		if typeof(raw_entry) != TYPE_DICTIONARY:
			continue


		var entry: Dictionary = raw_entry


		if str(
			entry.get(
				"player_id",
				""
			)
		) == SaveGame.player_id:

			my_entry = entry

			break


	# ========================================================
	# INFORMACIÓN PERSONAL
	# ========================================================

	var my_position := 0
	var my_score := 0


	if not my_entry.is_empty():

		my_position = int(
			my_entry.get(
				"position",
				0
			)
		)


		my_score = int(
			my_entry.get(
				"total_score",
				0
			)
		)


	position_label.text = (
		_get_position_text(
			my_position
		)
	)


	score_label.text = (
		"%d PUNTOS"
		% my_score
	)


	var total_rounds := int(
		data.get(
			"total_rounds",
			0
		)
	)


	rounds_label.text = (
		"%d RONDAS JUGADAS"
		% total_rounds
	)


	# ========================================================
	# RESULTADO
	# ========================================================

	var result := str(
		data.get(
			"result",
			""
		)
	)


	var winner_ids: Array = data.get(
		"winner_ids",
		[]
	)


	var i_am_winner := false


	for winner_id in winner_ids:

		if str(winner_id) == SaveGame.player_id:

			i_am_winner = true

			break


	if result == "DRAW":

		result_label.text = (
			"¡EMPATE!"
		)

	elif i_am_winner:

		if winner_ids.size() > 1:

			result_label.text = (
				"¡EMPATE EN PRIMER LUGAR!"
			)

		else:

			result_label.text = (
				"★ ¡GANASTE! ★"
			)

	else:

		result_label.text = (
			"PARTIDA TERMINADA"
		)


	# ========================================================
	# CREAR RANKING
	# ========================================================

	for raw_entry in ranking:

		if typeof(raw_entry) != TYPE_DICTIONARY:
			continue


		var entry: Dictionary = raw_entry


		_create_ranking_row(
			entry
		)


# ============================================================
# TEXTO DE POSICIÓN
# ============================================================

func _get_position_text(
	position: int
) -> String:

	match position:

		1:
			return "🥇 1.º LUGAR"

		2:
			return "🥈 2.º LUGAR"

		3:
			return "🥉 3.º LUGAR"

		_:

			if position > 0:

				return (
					"%d.º LUGAR"
					% position
				)


	return ""


# ============================================================
# CREAR FILA DEL RANKING
# ============================================================

func _create_ranking_row(
	entry: Dictionary
) -> void:

	var position := int(
		entry.get(
			"position",
			0
		)
	)


	var nickname := str(
		entry.get(
			"nickname",
			"Jugador"
		)
	)


	var player_id := str(
		entry.get(
			"player_id",
			""
		)
	)


	var score := int(
		entry.get(
			"total_score",
			0
		)
	)


	var is_me := (
		player_id ==
		SaveGame.player_id
	)


	# ========================================================
	# PANEL
	# ========================================================

	var panel := PanelContainer.new()

	panel.custom_minimum_size.y = 50.0


	var style := StyleBoxFlat.new()


	if is_me:

		style.bg_color = Color(
			0.24,
			0.25,
			0.45,
			1.0
		)

		style.border_color = Color(
			0.45,
			0.48,
			1.0,
			1.0
		)

		style.set_border_width_all(
			2
		)

	else:

		style.bg_color = Color(
			0.10,
			0.11,
			0.18,
			0.8
		)


	style.set_corner_radius_all(
		10
	)


	panel.add_theme_stylebox_override(
		"panel",
		style
	)


	# ========================================================
	# MARGEN
	# ========================================================

	var margin := MarginContainer.new()


	margin.add_theme_constant_override(
		"margin_left",
		14
	)

	margin.add_theme_constant_override(
		"margin_right",
		14
	)

	margin.add_theme_constant_override(
		"margin_top",
		8
	)

	margin.add_theme_constant_override(
		"margin_bottom",
		8
	)


	panel.add_child(
		margin
	)


	# ========================================================
	# CONTENIDO
	# ========================================================

	var row := HBoxContainer.new()

	row.add_theme_constant_override(
		"separation",
		10
	)

	margin.add_child(
		row
	)


	# ========================================================
	# POSICIÓN
	# ========================================================

	var position_text := Label.new()


	match position:

		1:
			position_text.text = "🥇"

		2:
			position_text.text = "🥈"

		3:
			position_text.text = "🥉"

		_:
			position_text.text = (
				"%d."
				% position
			)


	position_text.custom_minimum_size.x = 38.0

	position_text.add_theme_font_size_override(
		"font_size",
		18
	)


	row.add_child(
		position_text
	)


	# ========================================================
	# NOMBRE
	# ========================================================

	var name_label := Label.new()


	if is_me:

		name_label.text = (
			nickname +
			"  (TÚ)"
		)

	else:

		name_label.text = nickname


	name_label.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)


	name_label.text_overrun_behavior = (
		TextServer.OVERRUN_TRIM_ELLIPSIS
	)


	row.add_child(
		name_label
	)


	# ========================================================
	# PUNTOS
	# ========================================================

	var score_text := Label.new()


	score_text.text = (
		str(score)
	)


	score_text.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_RIGHT
	)


	score_text.add_theme_font_size_override(
		"font_size",
		18
	)


	row.add_child(
		score_text
	)


	# ========================================================
	# AÑADIR
	# ========================================================

	ranking_container.add_child(
		panel
	)


# ============================================================
# REVANCHA
# ============================================================

func _on_play_again_pressed() -> void:

	if leaving_scene:
		return


	play_again_button.disabled = true


	rematch_status_label.text = (
		"Esperando a los demás jugadores..."
	)


	OnlineManager.request_rematch()


# ============================================================
# ESTADO DE REVANCHA
# ============================================================

func _on_rematch_status_received(
	data: Dictionary
) -> void:

	var ready_count := int(
		data.get(
			"ready_count",
			0
		)
	)


	var required_count := int(
		data.get(
			"required_count",
			0
		)
	)


	rematch_status_label.text = (
		"Esperando jugadores...  %d / %d listos"
		% [
			ready_count,
			required_count
		]
	)


	_play_rematch_status_animation()


# ============================================================
# REVANCHA INICIADA
# ============================================================

func _on_rematch_started(
	_data: Dictionary
) -> void:

	if leaving_scene:
		return


	leaving_scene = true


	print(
		"Resultados: iniciando revancha."
	)


	rematch_status_label.text = (
		"¡Todos listos!"
	)


	await get_tree().create_timer(
		0.35
	).timeout


	OnlineManager.last_match_results.clear()


	get_tree().change_scene_to_file(
		"res://scenes/online_game.tscn"
	)


# ============================================================
# MENÚ
# ============================================================

func _on_menu_pressed() -> void:

	if leaving_scene:
		return


	leaving_scene = true


	OnlineManager.disconnect_from_server()

	OnlineManager.last_match_results.clear()


	get_tree().change_scene_to_file(
		"res://scenes/main.tscn"
	)


# ============================================================
# ANIMACIÓN DE ENTRADA
# ============================================================

func _play_intro_animation() -> void:

	result_card.modulate.a = 0.0

	result_card.scale = Vector2(
		0.90,
		0.90
	)


	result_card.pivot_offset = (
		result_card.size / 2.0
	)


	var tween := create_tween()

	tween.set_parallel(
		true
	)


	tween.tween_property(
		result_card,
		"modulate:a",
		1.0,
		0.25
	)


	tween.tween_property(
		result_card,
		"scale",
		Vector2.ONE,
		0.35
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)


# ============================================================
# ANIMACIÓN ESTADO REVANCHA
# ============================================================

func _play_rematch_status_animation() -> void:

	rematch_status_label.scale = Vector2.ONE

	rematch_status_label.pivot_offset = (
		rematch_status_label.size / 2.0
	)


	var tween := create_tween()


	tween.tween_property(
		rematch_status_label,
		"scale",
		Vector2(
			1.08,
			1.08
		),
		0.10
	)


	tween.tween_property(
		rematch_status_label,
		"scale",
		Vector2.ONE,
		0.15
	)
