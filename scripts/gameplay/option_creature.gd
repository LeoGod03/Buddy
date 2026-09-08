extends Area2D
class_name OptionCreature


signal selected(creature: OptionCreature)


@export var data: CreatureData

var color: CreatureData.CreatureColor
var expression: CreatureData.CreatureEmotion
var creature_size: CreatureData.CreatureSize
var shape: CreatureData.CreatureShape = (
	CreatureData.CreatureShape.BUDDY
)

@onready var body: Sprite2D = $Body
@onready var face: AnimatedSprite2D = $Face

@export_category("Shape Sprites")

@export var buddy_texture: Texture2D
@export var square_texture: Texture2D
@export var circle_texture: Texture2D
@export var octagon_texture: Texture2D
@export var trapezoid_texture: Texture2D

func _ready() -> void:
	input_event.connect(_on_input_event)

	if data == null:
		push_warning("%s no tiene CreatureData." % name)

		setup(
			CreatureData.CreatureColor.RED,
			CreatureData.CreatureEmotion.NEUTRAL,
			CreatureData.CreatureSize.MEDIUM
		)
		return

	print(
		name,
		" | ",
		data.display_name,
		" | color: ",
		CreatureData.CreatureColor.keys()[data.color],
		" | tamaño: ",
		CreatureData.CreatureSize.keys()[data.size],
		" | emoción: ",
		CreatureData.CreatureEmotion.keys()[data.emotion]
	)

	set_data(data)


func setup(
	new_color: CreatureData.CreatureColor,
	new_expression: CreatureData.CreatureEmotion,
	new_size: CreatureData.CreatureSize
) -> void:
	color = new_color
	expression = new_expression
	creature_size = new_size

	_apply_color()
	_apply_expression()
	_apply_size()
	_apply_shape()

func set_data(new_data: CreatureData) -> void:
	if new_data == null:
		push_error("OptionCreature recibió CreatureData null.")
		return

	data = new_data

	setup(
		data.color,
		data.emotion,
		data.size
	)

	set_shape(data.shape)


func _apply_color() -> void:
	match color:
		CreatureData.CreatureColor.RED:
			body.modulate = Color("#ef476f")

		CreatureData.CreatureColor.BLUE:
			body.modulate = Color("#118ab2")

		CreatureData.CreatureColor.GREEN:
			body.modulate = Color("#06d6a0")

		CreatureData.CreatureColor.YELLOW:
			body.modulate = Color("#ffd166")

		CreatureData.CreatureColor.PURPLE:
			body.modulate = Color("#9b5de5")
			
		CreatureData.CreatureColor.ORANGE:
			body.modulate = Color("#f77f00")

		CreatureData.CreatureColor.PINK:
			body.modulate = Color("#ff70a6")

		CreatureData.CreatureColor.BROWN:
			body.modulate = Color("#8d5524")
		
		CreatureData.CreatureColor.WHITE:
			body.modulate = Color("#ffff")
			
			
func _apply_expression() -> void:
	match expression:
		CreatureData.CreatureEmotion.NEUTRAL:
			face.play("neutral")

		CreatureData.CreatureEmotion.HAPPY:
			face.play("happy")

		CreatureData.CreatureEmotion.SAD:
			face.play("sad")

		CreatureData.CreatureEmotion.ANGRY:
			face.play("angry")
		
		CreatureData.CreatureEmotion.SURPRISED:
			face.play("surprised")
		
		CreatureData.CreatureEmotion.MOCKING:
			face.play("mocking")


func _apply_size() -> void:
	match creature_size:
		CreatureData.CreatureSize.SMALL:
			scale = Vector2.ONE * 2.0

		CreatureData.CreatureSize.MEDIUM:
			scale = Vector2.ONE * 3.5

		CreatureData.CreatureSize.LARGE:
			scale = Vector2.ONE * 4.5


func _on_input_event(
	_viewport: Node,
	event: InputEvent,
	_shape_idx: int
) -> void:
	if event is InputEventScreenTouch and event.pressed:
		select()
		return

	if (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.pressed
	):
		print("Clic detectado en: ", name)
		select()

static func random_color() -> CreatureData.CreatureColor:
	return randi() % CreatureData.CreatureColor.size()


static func random_expression() -> CreatureData.CreatureEmotion:
	return randi() % CreatureData.CreatureEmotion.size()


static func random_size() -> CreatureData.CreatureSize:
	return randi() % CreatureData.CreatureSize.size()


func select() -> void:
	selected.emit(self)

func set_shape(
	new_shape: CreatureData.CreatureShape
) -> void:
	shape = new_shape
	_apply_shape()
	
func _apply_shape() -> void:
	match shape:
		CreatureData.CreatureShape.BUDDY:
			body.texture = buddy_texture

		CreatureData.CreatureShape.SQUARE:
			body.texture = square_texture

		CreatureData.CreatureShape.CIRCLE:
			body.texture = circle_texture

		CreatureData.CreatureShape.OCTAGON:
			body.texture = octagon_texture

		CreatureData.CreatureShape.TRAPEZOID:
			body.texture = trapezoid_texture
