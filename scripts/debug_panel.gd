extends CanvasLayer

class_name DebugPanel


@onready var experiment: Label = %Experiment
@onready var favorite: Label = %FavoritePosition
@onready var confidence: Label = %Confidence
@onready var last_result: Label = %LastResult
@onready var fps: Label = %FPS


func _process(_delta):

	fps.text = "FPS: %d" % Engine.get_frames_per_second()


func update_data(data: Dictionary) -> void:
	experiment.text = "Experimento: " + data["experiment"]

	favorite.text = "Favorita: " + data["favorite"]

	confidence.text = "Confianza: %.1f" % data["confidence"]

	last_result.text = "Resultado: " + data["last_result"]
