extends Control


@onready var rule_image: TextureRect = %RuleImage
@onready var rule_title: Label = %RuleTitle
@onready var rule_description: Label = %RuleDescription
@onready var page_label: Label = %PageLabel

@onready var previous_button: Button = %PreviousButton
@onready var skip_button: Button = %SkipButton
@onready var next_button: Button = %NextButton


var current_page: int = 0


var rules: Array[Dictionary] = [
	{
		"title": "Sigue la instrucción",
		"description":
			"Selecciona la criatura que cumple con la instrucción."
	},
	{
		"title": "¡Cuidado!",
		"description":
			"Algunas instrucciones pueden pedirte que NO selecciones una característica."
	},
	{
		"title": "Sé rápido",
		"description":
			"Las respuestas correctas y rápidas obtienen más puntos."
	},
	{
		"title": "Supera a los demás",
		"description":
			"Después de las rondas podrás comparar tu puntuación con los demás jugadores."
	}
]


func _ready() -> void:

	previous_button.pressed.connect(
		_on_previous_pressed
	)

	next_button.pressed.connect(
		_on_next_pressed
	)

	skip_button.pressed.connect(
		_on_skip_pressed
	)
	
	OnlineManager.server_message.connect(
		_on_server_message
	)

	_show_page()


func _show_page() -> void:

	var rule := rules[current_page]

	rule_title.text = rule["title"]
	rule_description.text = rule["description"]

	page_label.text = (
		str(current_page + 1) +
		" / " +
		str(rules.size())
	)

	previous_button.disabled = (
		current_page == 0
	)

	if current_page == rules.size() - 1:
		next_button.text = "LISTO"
	else:
		next_button.text = "SIGUIENTE"


func _on_previous_pressed() -> void:

	if current_page <= 0:
		return

	current_page -= 1
	_show_page()


func _on_next_pressed() -> void:

	if current_page < rules.size() - 1:
		current_page += 1
		_show_page()
		return

	_finish_rules()


func _on_skip_pressed() -> void:
	_finish_rules()


func _finish_rules() -> void:

	previous_button.disabled = true
	next_button.disabled = true
	skip_button.disabled = true

	rule_title.text = "¡Listo!"

	rule_description.text = \
		"Esperando a los demás jugadores..."

	OnlineManager.send_player_ready()

func _on_server_message(data: Dictionary) -> void:

	var message_type := str(
		data.get("type", "")
	)

	if message_type == "ALL_PLAYERS_READY":

		print(
			"OnlineRules: todos los jugadores listos."
		)

		get_tree().change_scene_to_file(
			"res://scenes/online_game.tscn"
		)
