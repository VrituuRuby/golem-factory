extends Node
class_name PlayerMovement

@export var player: CharacterBody3D
@export var head: Node3D
@export var camera: Camera3D

@export var SPEED = 5.0
@export var JUMP_VELOCITY = 4.5
@export var GRAVITY = 12;

@export_range(0.1, 5.0, 0.1) var SENSITIVITY: float = 1.0
const BASE_SENSITIVITY = 0.0025;

# HEAD BOB VARIABLES
const BOB_FREQUENCY = 2.5;
const BOB_AMPLITUDE = 0.08;
var t_bob = 0.0;


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion && Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		player.rotate_y(-event.relative.x * BASE_SENSITIVITY * SENSITIVITY)
		camera.rotate_x(-event.relative.y * BASE_SENSITIVITY * SENSITIVITY)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-90), deg_to_rad(90))
	

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("sprint"):
		if SPEED == 5.0:
			SPEED = 10.0
		else:
			SPEED = 5.0
	if not player.is_on_floor():
		player.velocity.y -= GRAVITY * delta

	if Input.is_action_just_pressed("jump") and player.is_on_floor():
		player.velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (player.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if player.is_on_floor():
		if direction:
			player.velocity.x = direction.x * SPEED
			player.velocity.z = direction.z * SPEED
		else:
			player.velocity.x = lerp(player.velocity.x, direction.x, delta * 10)
			player.velocity.z = lerp(player.velocity.z, direction.z, delta  * 10)
	else: 
		player.velocity.x = lerp(player.velocity.x, direction.x * SPEED, delta * 3)
		player.velocity.z = lerp(player.velocity.z, direction.z * SPEED, delta * 3)

	t_bob += delta * player.velocity.length() * float(player.is_on_floor())
	camera.transform.origin = _headbob(t_bob)

	player.move_and_slide()

func _headbob(t: float) -> Vector3:
	var pos := Vector3.ZERO
	pos.y = sin(t * BOB_FREQUENCY) * BOB_AMPLITUDE
	pos.x = cos(t * BOB_FREQUENCY / 2) * BOB_AMPLITUDE
	return pos
