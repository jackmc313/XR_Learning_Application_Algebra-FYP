
extends Camera3D

@export var move_speed: float = 2.0
@export var fast_speed: float = 5.0
@export var mouse_sensitivity: float = 0.002
@export var vertical_speed: float = 2.0
@export var zoom_step: float = 3.0

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event):
	# Release the mouse with Escape
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# Click to capture the mouse again
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

		# Mouse wheel zoom
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			fov = clamp(fov - zoom_step, 40.0, 90.0)

		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			fov = clamp(fov + zoom_step, 40.0, 90.0)

	# Mouse look
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			rotate_y(-event.relative.x * mouse_sensitivity)

			rotate_object_local(
				Vector3.RIGHT,
				-event.relative.y * mouse_sensitivity
			)

			rotation.x = clamp(
				rotation.x,
				deg_to_rad(-85.0),
				deg_to_rad(85.0)
			)


func _process(delta):
	var input_dir = Vector2.ZERO

	if Input.is_key_pressed(KEY_W):
		input_dir.y += 1
	if Input.is_key_pressed(KEY_S):
		input_dir.y -= 1
	if Input.is_key_pressed(KEY_A):
		input_dir.x -= 1
	if Input.is_key_pressed(KEY_D):
		input_dir.x += 1

	var forward = -global_transform.basis.z
	forward.y = 0
	forward = forward.normalized()

	var right = global_transform.basis.x
	right.y = 0
	right = right.normalized()

	var direction = (right * input_dir.x + forward * input_dir.y).normalized()

	var speed = fast_speed if Input.is_key_pressed(KEY_SHIFT) else move_speed

	global_position += direction * speed * delta

	if Input.is_key_pressed(KEY_E):
		global_position.y += vertical_speed * delta

	if Input.is_key_pressed(KEY_Q):
		global_position.y -= vertical_speed * delta
