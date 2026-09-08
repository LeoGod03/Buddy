extends Node
class_name BuddyDialogueDatabase


var dialogues: Dictionary = {}


func _ready() -> void:
	load_database()


func load_database() -> void:

	var file := FileAccess.open(
		"res://data/buddy_dialogues.json",
		FileAccess.READ
	)

	if file == null:
		push_error("No se pudo abrir buddy_dialogues.json")
		return

	var text := file.get_as_text()

	var json := JSON.new()

	var error := json.parse(text)

	if error != OK:
		push_error(json.get_error_message())
		return

	dialogues = json.data
	
func get_random(path: String) -> String:

	var current = dialogues

	for key in path.split("."):

		if current is Dictionary:
			current = current.get(key)

		else:
			return ""

	if current is Array:

		if current.is_empty():
			return ""

		var translation_key: String = current.pick_random()

		return tr(translation_key)

	return ""
