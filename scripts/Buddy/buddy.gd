extends Node2D
class_name Buddy


@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var blink_timer: Timer = $BlinkTimer

var expression_version: int = 0

func _ready() -> void:
	animated_sprite.animation_finished.connect(
		_on_animation_finished
	)

	blink_timer.timeout.connect(_on_blink_timer_timeout)

	play_idle()


func play_idle() -> void:
	expression_version += 1
	blink_timer.stop()
	animated_sprite.play(&"idle")
	_schedule_next_blink()
	
	
func play_happy() -> void:
	expression_version += 1
	blink_timer.stop()
	animated_sprite.play("happy")


func play_laugh() -> void:
	expression_version += 1
	blink_timer.stop()
	animated_sprite.play("laugh")


func play_fail() -> void:
	expression_version += 1
	blink_timer.stop()
	animated_sprite.play("fail")


func play_blink() -> void:
	expression_version += 1
	blink_timer.stop()
	animated_sprite.play("blink")

func play_expression(
	animation_name: StringName,
	duration: float = 1.2
) -> void:
	if not animated_sprite.sprite_frames.has_animation(animation_name):
		push_warning(
			"Buddy no tiene la animación: %s" % animation_name
		)
		return

	expression_version += 1
	var current_version := expression_version

	blink_timer.stop()
	animated_sprite.play(animation_name)

	await get_tree().create_timer(duration).timeout

	if current_version != expression_version:
		return

	if animated_sprite.animation == animation_name:
		animated_sprite.play("idle")
		_schedule_next_blink()

func _schedule_next_blink() -> void:
	blink_timer.wait_time = randf_range(2.5, 6.0)
	blink_timer.start()


func _on_blink_timer_timeout() -> void:
	if animated_sprite.animation == &"idle":
		play_blink()
	else:
		_schedule_next_blink()


func _on_animation_finished() -> void:
	if animated_sprite.animation in [
		&"happy",
		&"laugh",
		&"fail",
		&"blink"
	]:
		animated_sprite.play("idle")
		_schedule_next_blink()

func play_round_start_expression() -> void:
	var possible_expressions: Array[StringName] = [
		&"neutral",
		&"suspicious",
		&"surprised"
	]

	var selected_expression: StringName = (
		possible_expressions.pick_random()
	)

	play_expression(selected_expression, 0.9)


func react_to_wrong_answer(
	reaction_time: float,
	time_limit: float
) -> void:
	if time_limit <= 0.0:
		play_fail()
		return

	var reaction_ratio := reaction_time / time_limit

	if reaction_ratio <= 0.35:
		play_expression(&"mocking", 1.0)
	elif reaction_ratio >= 0.85:
		play_expression(&"surprised", 1.0)
	else:
		play_fail()

func play_talk_animation() -> void:

	var original_scale := scale

	var tween := create_tween()

	tween.tween_property(
		self,
		"scale",
		Vector2(original_scale.x * 1.03, original_scale.y * 0.97),
		0.06
	)

	tween.tween_property(
		self,
		"scale",
		Vector2(original_scale.x * 0.98, original_scale.y * 1.02),
		0.06
	)

	tween.tween_property(
		self,
		"scale",
		original_scale,
		0.06
	)
