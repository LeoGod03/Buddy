extends Node



func _ready() -> void:
	OnlineManager.connect_to_server()
