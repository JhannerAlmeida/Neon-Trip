class_name PlayerController
extends CharacterBody3D

@export_category("Preferences")
@export var camera: Node3D
@export var camera_pivot: Node3D
@export var mouse: MouseCaptureComponent

@export_category("Movement Settings")
@export var speed: float = 22.0
@export var acceleration: float = 512.0
@export var deceleration: float = 512.0
@export var jump_velocity: float = 4.5

@export_category("Look & Sway Settings")
@export var min_pitch_deg: float = -90.0
@export var max_pitch_deg: float = 90.0
@export var sway_roll_deg: float = 2.0
@export var look_sway_roll_deg: float = 1.5
@export var sway_speed: float = 8.0

@export_category("Head Bob Settings")
@export var bob_enabled: bool = true
@export var bob_frequency: float = 10.0
@export var bob_vertical_amp: float = 0.04
@export var bob_horizontal_amp: float = 0.025
@export var bob_reset_speed: float = 10.0

var _bob_time: float = 0.0
var _camera_base_pos: Vector3 = Vector3.ZERO
var _has_camera_base_pos: bool = false

var _input_dir: Vector2 = Vector2.ZERO
var _pitch: float = 0.0
var _sway_roll: float = 0.0

func _ready() -> void:
	if camera != null:
		_camera_base_pos = camera.position
		_has_camera_base_pos = true

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	_input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")

	var look_delta: Vector2 = Vector2.ZERO
	if mouse != null:
		look_delta = mouse.consume_mouse_input()

	_apply_mouse_look(look_delta)
	_apply_camera_sway(delta, look_delta)

	var basis_source := camera.global_transform.basis if camera != null else global_transform.basis
	var forward := basis_source.z
	forward.y = 0.0
	forward = forward.normalized()

	var right := basis_source.x
	right.y = 0.0
	right = right.normalized()

	var direction := (right * _input_dir.x + forward * _input_dir.y).normalized()

	var horizontal_velocity := Vector2(velocity.x, velocity.z)
	var target_horizontal := Vector2(direction.x, direction.z) * speed

	if direction != Vector3.ZERO:
		horizontal_velocity = horizontal_velocity.move_toward(target_horizontal, acceleration * delta)
	else:
		horizontal_velocity = horizontal_velocity.move_toward(Vector2.ZERO, deceleration * delta)

	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.y

	move_and_slide()


func _apply_mouse_look(look_delta: Vector2) -> void:
	if look_delta == Vector2.ZERO:
		return

	rotate_y(look_delta.x)

	_pitch = clamp(
		_pitch + look_delta.y,
		deg_to_rad(min_pitch_deg),
		deg_to_rad(max_pitch_deg)
	)

	var pitch_target := camera_pivot if camera_pivot != null else camera
	if pitch_target != null:
		pitch_target.rotation.x = _pitch


func _apply_camera_sway(delta: float, look_delta: Vector2) -> void:
	var sway_target := camera if camera != null else camera_pivot
	if sway_target == null:
		return

	var move_tilt: float = -_input_dir.x * deg_to_rad(sway_roll_deg)
	var look_tilt: float = clamp(look_delta.x * 15.0, -1.0, 1.0) * deg_to_rad(look_sway_roll_deg)
	var desired_roll: float = move_tilt + look_tilt

	_sway_roll = lerp(_sway_roll, desired_roll, clamp(sway_speed * delta, 0.0, 1.0))
	sway_target.rotation.z = _sway_roll

func _apply_head_bob(delta: float) -> void:
	if camera == null:
		return

	if not _has_camera_base_pos:
		_camera_base_pos = camera.position
		_has_camera_base_pos = true

	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	var is_moving_on_floor := bob_enabled and is_on_floor() and horiz_speed > 0.1

	var target_offset := Vector3.ZERO
	if is_moving_on_floor:
		var speed_factor: float = clamp(horiz_speed / max(speed, 0.1), 0.2, 1.5)
		_bob_time += delta * bob_frequency * speed_factor
		target_offset.x = cos(_bob_time * 0.5) * bob_horizontal_amp
		target_offset.y = abs(sin(_bob_time)) * bob_vertical_amp
	else:
		_bob_time = 0.0

	var desired_pos: Vector3 = _camera_base_pos + target_offset
	camera.position = camera.position.lerp(desired_pos, clamp(bob_reset_speed * delta, 0.0, 1.0))

func update_rotation(rotation_input: Vector3) -> void:
	global_transform.basis = Basis.from_euler(Vector3(0.0, rotation_input.y, 0.0))
