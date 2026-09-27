extends Control
class_name OptionCard


@onready var visual_root: Control = $VisualRoot
@onready var panel: PanelContainer = $VisualRoot/CardPanel
@onready var creature: OptionCreature =%OptionCreature
@onready var click_button: Button = %ClickButton

const COLOR_NORMAL := Color("2C2F48")
const COLOR_CORRECT := Color("44D66B")
const COLOR_INCORRECT := Color("E04F5F")


var data: CreatureData
var panel_style: StyleBoxFlat
var base_scale := Vector2.ONE
var animation_tween: Tween
var is_interactable: bool = true


func _ready() -> void:
	click_button.pressed.connect(_on_click_button_pressed)
	pivot_offset = size / 2.0
	base_scale = scale

	var original_style := panel.get_theme_stylebox("panel")

	if original_style is StyleBoxFlat:
		panel_style = original_style.duplicate() as StyleBoxFlat
		panel.add_theme_stylebox_override(
			"panel",
			panel_style
		)

	if creature == null:
		push_error("OptionCard: OptionCreature es null.")
		return

	if not creature.input_event.is_connected(
		_on_creature_input_event
	):
		creature.input_event.connect(
			_on_creature_input_event
		)

func _on_click_button_pressed() -> void:
	creature.select()

func set_data(new_data: CreatureData) -> void:
	if new_data == null:
		push_error("OptionCard recibió CreatureData null.")
		return

	data = new_data

	if creature == null:
		push_error("OptionCard: OptionCreature es null.")
		return

	creature.set_data(data)


func get_creature() -> OptionCreature:
	return creature


func _animate_panel_color(target_color: Color) -> void:
	if panel_style == null:
		return

	var tween := create_tween()

	tween.tween_property(
		panel_style,
		"bg_color",
		target_color,
		0.15
	)


func _on_creature_input_event(
	_viewport: Node,
	event: InputEvent,
	_shape_idx: int
) -> void:
	if not is_interactable:
		return

	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton

		if mouse_event.button_index != MOUSE_BUTTON_LEFT:
			return

		if mouse_event.pressed:
			animate_pressed()
		else:
			animate_released()

	elif event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch

		if touch_event.pressed:
			animate_pressed()
		else:
			animate_released()


func show_normal() -> void:
	_kill_animation()

	visual_root.position = Vector2.ZERO
	visual_root.scale = Vector2.ONE
	visual_root.modulate.a = 1.0
	scale = base_scale

	if panel_style != null:
		panel_style.bg_color = COLOR_NORMAL


func show_correct() -> void:
	_animate_panel_color(COLOR_CORRECT)
	play_correct_animation()


func show_incorrect() -> void:
	_animate_panel_color(COLOR_INCORRECT)
	play_incorrect_animation()


func animate_pressed() -> void:
	_kill_animation()

	animation_tween = create_tween()
	animation_tween.set_trans(Tween.TRANS_QUAD)
	animation_tween.set_ease(Tween.EASE_OUT)

	animation_tween.tween_property(
		self,
		"scale",
		base_scale * 0.94,
		0.08
	)


func set_interactable(value: bool) -> void:
	is_interactable = value

	if not is_interactable:
		animate_released()


func animate_released() -> void:
	_kill_animation()

	animation_tween = create_tween()
	animation_tween.set_trans(Tween.TRANS_BACK)
	animation_tween.set_ease(Tween.EASE_OUT)

	animation_tween.tween_property(
		self,
		"scale",
		base_scale,
		0.18
	)


func _kill_animation() -> void:
	if animation_tween != null:
		animation_tween.kill()

	animation_tween = null


func play_correct_animation() -> void:
	_kill_animation()

	scale = base_scale

	animation_tween = create_tween()
	animation_tween.set_trans(Tween.TRANS_BACK)
	animation_tween.set_ease(Tween.EASE_OUT)

	animation_tween.tween_property(
		self,
		"scale",
		base_scale * 1.08,
		0.12
	)

	animation_tween.tween_property(
		self,
		"scale",
		base_scale,
		0.18
	)


func play_incorrect_animation() -> void:
	_kill_animation()

	visual_root.position = Vector2.ZERO

	animation_tween = create_tween()
	animation_tween.set_trans(Tween.TRANS_SINE)
	animation_tween.set_ease(Tween.EASE_IN_OUT)

	animation_tween.tween_property(
		visual_root,
		"position:x",
		-10.0,
		0.05
	)

	animation_tween.tween_property(
		visual_root,
		"position:x",
		10.0,
		0.08
	)

	animation_tween.tween_property(
		visual_root,
		"position:x",
		-7.0,
		0.07
	)

	animation_tween.tween_property(
		visual_root,
		"position:x",
		7.0,
		0.06
	)

	animation_tween.tween_property(
		visual_root,
		"position:x",
		0.0,
		0.06
	)


func play_intro(delay: float) -> void:
	visual_root.modulate.a = 0.0
	visual_root.scale = Vector2(0.8, 0.8)

	await get_tree().create_timer(delay).timeout

	var tween := create_tween()
	tween.set_parallel(true)

	tween.tween_property(
		visual_root,
		"modulate:a",
		1.0,
		0.18
	)

	tween.tween_property(
		visual_root,
		"scale",
		Vector2.ONE,
		0.22
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)


func get_data() -> CreatureData:
	if creature == null:
		return null

	return creature.data

func set_active(value: bool) -> void:
	visible = value
	is_interactable = value

	if click_button != null:
		click_button.disabled = not value

	if creature != null:
		creature.visible = value
		creature.input_pickable = value

	if not value:
		animate_released()
