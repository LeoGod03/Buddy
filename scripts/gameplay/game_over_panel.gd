extends ColorRect

class_name GameOverPanel


signal retry_requested
signal menu_requested




@onready var buddy: Node2D = %BuddyEnd
@onready var buddy_sprite: AnimatedSprite2D = (
	buddy.get_node("AnimatedSprite2D") as AnimatedSprite2D
)
@onready var buddy_message_label: Label = %BuddyMessageLabel
@onready var score_label: Label = %ScoreLabelEnd
@onready var best_streak_label: Label = %BestStreakLabel
@onready var retry_button: Button = %RetryButton
@onready var card_panel: PanelContainer = %CardPanel

@onready var title_label: Label = %TitleLabel
@onready var divider: HSeparator = %Divider
@onready var score_title_label: Label = %ScoreTitleLabel
@onready var menu_button: Button = %MenuButton
var buddy_base_scale := Vector2.ONE

func _ready() -> void:
	hide()
	
	buddy_base_scale = buddy.scale
	
	retry_button.pressed.connect(
		_on_retry_button_pressed
	)
	
	menu_button.pressed.connect(
		func():
			menu_requested.emit()
	)
	if not buddy_sprite.animation_finished.is_connected(_on_buddy_animation_finished):
		buddy_sprite.animation_finished.connect(
			_on_buddy_animation_finished
		)


func show_results(
	final_score: int,
	best_streak: int
) -> void:
	score_label.text = str(final_score)

	best_streak_label.text = (
		"🔥Mejor racha: \n %d" % best_streak
	)

	buddy_message_label.text = _get_buddy_message(
		final_score,
		best_streak
	)

	_update_buddy_expression(
		final_score,
		best_streak
	)

	show()
	_play_appear_animation()


func hide_panel() -> void:
	hide()

	card_panel.scale = Vector2.ONE
	card_panel.modulate = Color.WHITE

	buddy.scale = buddy_base_scale
	buddy.modulate = Color.WHITE

	buddy_message_label.modulate = Color.WHITE
	retry_button.modulate = Color.WHITE

	color.a = 0.72


func _get_buddy_message(
	final_score: int,
	best_streak: int
) -> String:
	if final_score <= 4:
		return "Eso terminó rápido... ¿estabas distraído?"

	if final_score <= 11:
		return "No estuvo mal. Ya empezaba a observar un patrón."

	if final_score <= 20:
		return "Pensabas rápido. A veces demasiado rápido."

	if final_score <= 32:
		return "Casi logras sorprenderme."

	if best_streak >= 20:
		return "Impresionante. Tendré que hacer esto más difícil."

	return "Nada mal. Creo que ya estoy entendiendo cómo piensas."


func _update_buddy_expression(
	final_score: int,
	best_streak: int
) -> void:
	if final_score <= 4:
		buddy_sprite.play("mocking")
		return

	if final_score <= 11:
		buddy_sprite.play("neutral")
		return

	if final_score <= 20:
		buddy_sprite.play("surprised")
		return

	if final_score <= 32:
		buddy_sprite.play("suspicious")
		return

	if best_streak >= 20:
		buddy_sprite.play("happy")
		return

	buddy_sprite.play("neutral")


func _on_retry_button_pressed() -> void:
	retry_button.disabled = true

	var tween := create_tween()

	tween.set_parallel(true)

	tween.tween_property(
		card_panel,
		"scale",
		Vector2(0.8, 0.8),
		0.20
	)

	tween.tween_property(
		card_panel,
		"modulate:a",
		0.0,
		0.20
	)

	tween.tween_property(
		self,
		"color:a",
		0.0,
		0.25
	)

	await tween.finished

	hide_panel()

	card_panel.scale = Vector2.ONE
	card_panel.modulate.a = 1.0

	color.a = 0.72

	retry_button.disabled = false

	retry_requested.emit()

func _play_appear_animation() -> void:
	card_panel.pivot_offset = card_panel.size / 2.0
	card_panel.scale = Vector2(0.75, 0.75)
	card_panel.modulate.a = 0.0

	buddy.scale = buddy_base_scale * 0.8
	buddy.modulate.a = 0.0

	buddy_message_label.modulate.a = 0.0
	retry_button.modulate.a = 0.0
	menu_button.modulate.a = 0.0
	var tween := create_tween()
	tween.set_parallel(true)

	tween.tween_property(
		card_panel,
		"scale",
		Vector2.ONE,
		0.35
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	tween.tween_property(
		card_panel,
		"modulate:a",
		1.0,
		0.20
	)

	await tween.finished

	_play_buddy_intro()

func _play_buddy_intro() -> void:
	var tween := create_tween()
	tween.set_parallel(true)

	tween.tween_property(
		buddy,
		"scale",
		buddy_base_scale,
		0.35
	)

	tween.tween_property(
		buddy,
		"modulate:a",
		1.0,
		0.25
	)

	await tween.finished

	var fade := create_tween()
	fade.set_parallel(true)

	fade.tween_property(
		buddy_message_label,
		"modulate:a",
		1.0,
		0.20
	)

	fade.tween_property(
		retry_button,
		"modulate:a",
		1.0,
		0.20
	)
	fade.tween_property(
		menu_button,
		"modulate:a",
		1.0,
		0.20
	)

func _on_buddy_animation_finished() -> void:
	var one_shot_animations := [
		"happy",
		"surprised",
		"mocking",
		"suspicious"
	]

	if buddy_sprite.animation in one_shot_animations:
		buddy_sprite.play("idle")
