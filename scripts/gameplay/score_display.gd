extends PanelContainer
class_name ScoreDisplay


@onready var score_label: Label = %ScoreLabel

var score_tween: Tween
var popup_tween: Tween

var popup_label: Label
var popup_origin: Vector2


func _ready() -> void:
	_create_popup_label()
	show_score(0, 0)


func show_score(score: int, points_added: int = 0) -> void:
	score_label.text = str(score)
	_animate_score()

	if points_added > 0:
		_show_points_popup(points_added)


func _animate_score() -> void:
	if score_tween != null:
		score_tween.kill()

	score_label.pivot_offset = score_label.size / 2.0
	score_label.scale = Vector2(1.25, 1.25)

	score_tween = create_tween()
	score_tween.tween_property(
		score_label,
		"scale",
		Vector2.ONE,
		0.22
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _create_popup_label() -> void:
	popup_label = Label.new()
	popup_label.text = "+1"
	popup_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup_label.visible = false
	popup_label.z_index = 10

	add_child(popup_label)

	popup_label.set_anchors_preset(Control.PRESET_CENTER)
	popup_label.position = Vector2(
		size.x * 0.5 - 20.0,
		size.y * 0.5 - 10.0
	)

	popup_origin = popup_label.position


func _show_points_popup(points_added: int) -> void:
	if popup_tween != null:
		popup_tween.kill()

	popup_label.text = "+%d" % points_added
	popup_label.visible = true
	popup_label.position = popup_origin
	popup_label.modulate.a = 1.0
	popup_label.scale = Vector2(0.8, 0.8)
	popup_label.pivot_offset = popup_label.size / 2.0

	popup_tween = create_tween()
	popup_tween.set_parallel(true)

	popup_tween.tween_property(
		popup_label,
		"position",
		popup_origin + Vector2(0.0, -30.0),
		0.45
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	popup_tween.tween_property(
		popup_label,
		"modulate:a",
		0.0,
		0.45
	)

	popup_tween.tween_property(
		popup_label,
		"scale",
		Vector2.ONE,
		0.18
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	popup_tween.finished.connect(
		func() -> void:
			popup_label.visible = false
	)
	
