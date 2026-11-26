class_name MouseCaptureComponent extends Node

@export var debug : bool = false
@export_category("Mouse Settings")
@export var current_mode : Input.MouseMode = Input.MOUSE_MODE_CAPTURED
@export var sensi : float = 0.05

var _capture_mouse : bool
var _mouse_input : Vector2

func _unhandled_input(event: InputEvent) -> void:
	_capture_mouse = event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if _capture_mouse:
		_mouse_input.x += -event.screen_relative.x * sensi
		_mouse_input.x += -event.screen_relative.x * sensi
	if debug:
		print(_mouse_input)

func _ready() -> void:
	Input.mouse_mode = current_mode

func _process(_delta: float) -> void:
	_mouse_input = Vector2.ZERO
