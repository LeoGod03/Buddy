extends Control

signal profile_completed


@onready var nickname_input: LineEdit = %NickNameInput
@onready var age_range_option: OptionButton = %AgeRangeOption
@onready var continue_button: Button = %ContinueButton
@onready var sex_option: OptionButton = %SexOption


const AGE_RANGE_VALUES: Array[String] = [
	"",
	"under_18",
	"18_24",
	"25_34",
	"35_44",
	"45_54",
	"55_plus"
]

const SEX_VALUES: Array[String] = [
	"",
	"male",
	"female",
	"prefer_not_to_say"
]

func _ready() -> void:
	_setup_age_ranges()
	_setup_sex_options()

	continue_button.pressed.connect(
		_on_continue_pressed
	)

func _on_continue_pressed() -> void:
	var nickname := nickname_input.text.strip_edges()

	if nickname.is_empty():
		print("Debes escribir un nickname.")
		return

	if age_range_option.selected == 0:
		print("Debes seleccionar un rango de edad.")
		return

	if sex_option.selected == 0:
		print("Debes seleccionar una opción de sexo.")
		return

	var age_range := AGE_RANGE_VALUES[
		age_range_option.selected
	]

	var sex := SEX_VALUES[
		sex_option.selected
	]

	SaveGame.player_nickname = nickname
	SaveGame.player_age_range = age_range
	SaveGame.player_sex = sex
	SaveGame.profile_configured = true

	SaveGame.save_game()

	profile_completed.emit()


func _setup_age_ranges() -> void:
	age_range_option.clear()

	age_range_option.add_item("Selecciona tu rango")
	age_range_option.add_item("Menor de 18")
	age_range_option.add_item("18 - 24")
	age_range_option.add_item("25 - 34")
	age_range_option.add_item("35 - 44")
	age_range_option.add_item("45 - 54")
	age_range_option.add_item("55+")

	age_range_option.select(0)


func _setup_sex_options() -> void:
	sex_option.clear()

	sex_option.add_item("Selecciona una opción")
	sex_option.add_item("Masculino")
	sex_option.add_item("Femenino")
	sex_option.add_item("Prefiero no decirlo")

	sex_option.select(0)
