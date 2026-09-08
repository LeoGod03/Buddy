extends PanelContainer
class_name StreakDisplay

@onready var streak_label: Label = %StreakLabel

var streak_tween: Tween


func _ready() -> void:
	hide_streak()


func show_streak(streak: int) -> void:

	if streak < 2:
		hide_streak()
		return

	if streak_tween != null:
		streak_tween.kill()

	visible = true
	modulate.a = 1.0

	# ---------- TEXTO ----------
	if streak >= 20:
		streak_label.text = "¡IMPARABLE! x%d" % streak
		streak_label.modulate = Color("#c77dff")

	elif streak >= 10:
		streak_label.text = "¡INCREÍBLE! x%d" % streak
		streak_label.modulate = Color("#ff9f1c")

	elif streak >= 5:
		streak_label.text = "¡RACHA! x%d" % streak
		streak_label.modulate = Color("#ffd60a")

	else:
		streak_label.text = "Racha x%d" % streak
		streak_label.modulate = Color.WHITE

	# ---------- ANIMACIÓN ----------
	pivot_offset = size / 2.0

	scale = Vector2(0.55, 0.55)
	rotation_degrees = 0.0

	streak_tween = create_tween()

	streak_tween.set_parallel(true)

	streak_tween.tween_property(
		self,
		"scale",
		Vector2(1.15, 1.15),
		0.18
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	streak_tween.tween_property(
		self,
		"rotation_degrees",
		4.0,
		0.10
	)

	await streak_tween.finished

	var settle := create_tween()

	settle.set_parallel(true)

	settle.tween_property(
		self,
		"scale",
		Vector2.ONE,
		0.08
	)

	settle.tween_property(
		self,
		"rotation_degrees",
		0.0,
		0.08
	)

	await settle.finished

	await get_tree().create_timer(0.65).timeout

	var fade := create_tween()

	fade.tween_property(
		self,
		"modulate:a",
		0.0,
		0.25
	)

	await fade.finished

	hide_streak()


func hide_streak() -> void:

	if streak_tween != null:
		streak_tween.kill()

	visible = false
	modulate.a = 1.0
	scale = Vector2.ONE
	rotation_degrees = 0.0
