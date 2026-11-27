class_name MouseCaptureComponent extends Node

@export var debug: bool = false
@export_category("Mouse Settings")
@export var current_mode: Input.MouseMode = Input.MOUSE_MODE_CAPTURED
@export var sensi: float = 0.003

var _mouse_input: Vector2 = Vector2.ZERO


func _ready() -> void:
	Input.mouse_mode = current_mode


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		var next_mode := Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		Input.mouse_mode = next_mode
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_mouse_input.x += -event.screen_relative.x * sensi
		_mouse_input.y += -event.screen_relative.y * sensi
		if debug:
			print(_mouse_input)


func consume_mouse_input() -> Vector2:
	var delta_input := _mouse_input
	_mouse_input = Vector2.ZERO
	return delta_input
