extends Control


@onready var scene_container: Control = $SceneContainer


func _ready() -> void:
	SaveGame.load_game()
	
	if SaveGame.profile_configured:
		show_main_menu()
	else:
		show_profile_setup()

func show_main_menu() -> void:
	_clear_scene()

	var menu := preload(
		"res://scenes/main_menu.tscn"
	).instantiate()

	scene_container.add_child(menu)

	menu.play_pressed.connect(start_game)
	menu.settings_pressed.connect(show_settings)
	menu.statistics_pressed.connect(show_statistics)

func start_game() -> void:
	print("Main recibió play_pressed")

	_clear_scene()

	var gameplay := preload(
		"res://scenes/gameplay.tscn"
	).instantiate()

	scene_container.add_child(gameplay)


func _clear_scene() -> void:
	for child in scene_container.get_children():
		child.queue_free()

func show_settings() -> void:

	_clear_scene()

	var settings := preload(
		"res://scenes/settings_menu.tscn"
	).instantiate()

	scene_container.add_child(settings)

	settings.back_pressed.connect(show_main_menu)

func show_statistics() -> void:

	_clear_scene()

	var statistics := preload(
		"res://scenes/statics_menu.tscn"
	).instantiate()

	scene_container.add_child(statistics)

	statistics.back_pressed.connect(
		show_main_menu
	)

func show_profile_setup() -> void:
	_clear_scene()

	var profile_setup := preload(
		"res://scenes/profile_setup.tscn"
	).instantiate()

	scene_container.add_child(profile_setup)

	profile_setup.profile_completed.connect(
		show_main_menu
	)
