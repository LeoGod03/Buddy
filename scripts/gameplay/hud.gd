extends Control
class_name HUD


@onready var instruction_label: RichTextLabel = %InstructionLabel
@onready var timer_label: Label = %TimerLabel

var instruction_tween: Tween
var timer_tween: Tween

var previous_second: int = -1
var timer_is_critical: bool = false

func show_instruction(text: String) -> void:
	if instruction_tween != null:
		instruction_tween.kill()

	instruction_label.text = text
	instruction_label.modulate.a = 0.0
	instruction_label.scale = Vector2(0.85, 0.85)
	instruction_label.pivot_offset = (
		instruction_label.size / 2.0
	)

	instruction_tween = create_tween()
	instruction_tween.set_parallel(true)

	instruction_tween.tween_property(
		instruction_label,
		"modulate:a",
		1.0,
		0.18
	)

	instruction_tween.tween_property(
		instruction_label,
		"scale",
		Vector2.ONE,
		0.25
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func show_timer(time: float) -> void:
	var displayed_second := ceili(time)

	timer_label.text = str(displayed_second)

	if displayed_second != previous_second:
		previous_second = displayed_second
		_animate_timer_tick()

	if time <= 2.0 and time > 0.0:
		_set_timer_critical(true)
	else:
		_set_timer_critical(false)



func _animate_timer_tick() -> void:
	if timer_tween != null:
		timer_tween.kill()

	timer_label.pivot_offset = timer_label.size / 2.0
	timer_label.scale = Vector2(1.18, 1.18)

	timer_tween = create_tween()
	timer_tween.tween_property(
		timer_label,
		"scale",
		Vector2.ONE,
		0.16
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	

func _set_timer_critical(is_critical: bool) -> void:
	if timer_is_critical == is_critical:
		return

	timer_is_critical = is_critical

	if is_critical:
		timer_label.modulate = Color("#ef476f")
	else:
		timer_label.modulate = Color.WHITE

func reset_timer_visual() -> void:
	previous_second = -1
	timer_is_critical = false
	timer_label.modulate = Color.WHITE
	timer_label.scale = Vector2.ONE
