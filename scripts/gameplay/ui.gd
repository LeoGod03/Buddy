extends Control


@onready var main_margin: MarginContainer = $MainMargin


func _ready() -> void:
	_apply_safe_area()


func _apply_safe_area() -> void:
	if not OS.has_feature("mobile"):
		return

	var safe_area: Rect2i = DisplayServer.get_display_safe_area()
	var screen_size: Vector2i = DisplayServer.screen_get_size()

	var margin_left: int = safe_area.position.x
	var margin_top: int = safe_area.position.y

	var margin_right: int = (
		screen_size.x
		- safe_area.position.x
		- safe_area.size.x
	)

	var margin_bottom: int = (
		screen_size.y
		- safe_area.position.y
		- safe_area.size.y
	)

	main_margin.add_theme_constant_override(
		"margin_left",
		margin_left
	)

	main_margin.add_theme_constant_override(
		"margin_top",
		margin_top
	)

	main_margin.add_theme_constant_override(
		"margin_right",
		margin_right
	)

	main_margin.add_theme_constant_override(
		"margin_bottom",
		margin_bottom
	)
