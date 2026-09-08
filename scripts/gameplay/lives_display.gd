extends Control

class_name LivesDisplay


@export var full_heart: Texture2D
@export var empty_heart: Texture2D

@onready var hearts := [
	$HBoxContainer/Heart1,
	$HBoxContainer/Heart2,
	$HBoxContainer/Heart3
]


func update_lives(lives: int) -> void:
	for i in range(hearts.size()):
		if i < lives:
			hearts[i].texture = full_heart
		else:
			hearts[i].texture = empty_heart
