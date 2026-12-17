class_name PlayerController
extends CharacterBody3D
## Giocatore in prima persona: WASD, mouse per guardare, Spazio per saltare, Shift per correre.

@export var spawn_position: Vector3 = Vector3(0.0, 0.05, 2.6)
@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.0
@export var jump_velocity: float = 5.2
@export var gravity: float = 16.0
@export var acceleration: float = 28.0
@export var air_control: float = 9.0
@export var mouse_sensitivity: float = 0.0022

@onready var head: Node3D = $Head

var controls_enabled: bool = false
var _pitch: float = 0.0


func _ready() -> void:
	floor_snap_length = 0.3
	floor_max_angle = deg_to_rad(46.0)


func reset_to_spawn() -> void:
	global_position = spawn_position
	rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	_pitch = 0.0
	head.rotation = Vector3.ZERO


## Applica uno spostamento del mouse: X ruota il corpo, Y inclina la testa.
func apply_look(relative: Vector2) -> void:
	rotate_y(-relative.x * mouse_sensitivity)
	_pitch = clampf(
		_pitch - relative.y * mouse_sensitivity,
		deg_to_rad(-85.0),
		deg_to_rad(85.0)
	)
	head.rotation.x = _pitch


func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled:
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event is InputEventMouseMotion:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		apply_look(motion.relative)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	if not controls_enabled:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * 2.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * 2.0 * delta)
		move_and_slide()
		return

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_vector: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction: Vector3 = (transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	var speed: float = sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var target_x: float = direction.x * speed
	var target_z: float = direction.z * speed
	var accel: float = acceleration if is_on_floor() else air_control

	velocity.x = move_toward(velocity.x, target_x, accel * delta)
	velocity.z = move_toward(velocity.z, target_z, accel * delta)
	move_and_slide()
