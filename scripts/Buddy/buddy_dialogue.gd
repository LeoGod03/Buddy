extends Control
class_name BuddyDialogue

@onready var label: Label = %DialogueLabel
@onready var buddy: Buddy = %Buddy

func _ready():
	hide()

func show_text(text: String) -> void:

	label.text = text

	modulate.a = 0.0
	scale = Vector2(0.9, 0.9)

	show()

	if buddy:
		buddy.play_talk_animation()

	var tween := create_tween()

	tween.set_parallel(true)

	tween.tween_property(
		self,
		"modulate:a",
		1.0,
		0.15
	)

	tween.tween_property(
		self,
		"scale",
		Vector2.ONE,
		0.15
	)


func clear() -> void:

	var tween := create_tween()

	tween.tween_property(
		self,
		"modulate:a",
		0.0,
		0.12
	)

	await tween.finished

	label.text = ""
	hide()
