extends CharacterBody3D
# A player with a camera behind them. The mouse turns the camera, the wheel moves it near or far.
# The camera never goes into a wall, because it hangs on a SpringArm3D.

@export var walk_speed := 1.8
@export var run_speed := 4.5
@export var jump_speed := 4.6
@export var mouse_speed := 0.15  # degrees for each point the mouse moves
@export var look_down := -70.0  # in degrees
@export var look_up := 35.0
@export var near := 1.5  # in meters
@export var far := 6.0

var wanted_length := 3.5

@onready var arm: SpringArm3D = $SpringArm3D
@onready var model: Node3D = $Model
@onready var pictures: AnimationPlayer = $Model/AnimationPlayer


func _ready() -> void:
	arm.add_excluded_object(get_rid())  # the arm must not hit the player
	arm.spring_length = wanted_length
	for animation: String in ["Idle", "Walk", "Run"]:
		pictures.get_animation(animation).loop_mode = Animation.LOOP_LINEAR


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			wanted_length = maxf(near, wanted_length - 0.4)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			wanted_length = minf(far, wanted_length + 0.4)
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # a click hides the mouse
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(event.relative * mouse_speed)
	elif event.is_action_pressed("ui_cancel"):  # Escape gives the mouse back
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func look(degrees: Vector2) -> void:
	arm.rotation_degrees.y = wrapf(arm.rotation_degrees.y - degrees.x, -180.0, 180.0)
	arm.rotation_degrees.x = clampf(arm.rotation_degrees.x - degrees.y, look_down, look_up)


func _physics_process(delta: float) -> void:
	# A gamepad turns the camera with the right stick.
	var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if stick.length() > 0.2:
		look(stick * 150.0 * delta)
	arm.spring_length = lerpf(arm.spring_length, wanted_length, 1.0 - exp(-10.0 * delta))

	# "Forward" is where the camera looks, not where the player looks.
	var keys := walk_keys()
	var direction := Vector3(keys.x, 0.0, keys.y).rotated(Vector3.UP, arm.rotation.y)
	var speed := run_speed if Input.is_physical_key_pressed(KEY_SHIFT) else walk_speed
	velocity.x = move_toward(velocity.x, direction.x * speed, 25.0 * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, 25.0 * delta)
	velocity.y -= 12.0 * delta
	if is_on_floor() and Input.is_action_just_pressed("ui_accept"):  # Space
		velocity.y = jump_speed
	move_and_slide()

	# With the back to a wall the camera comes very near. Then the player is hidden.
	model.visible = arm.get_hit_length() > 0.8

	# Only the model turns. The body and the camera stay as they are.
	if direction != Vector3.ZERO:
		var angle := atan2(direction.x, direction.z)
		model.rotation.y = lerp_angle(model.rotation.y, angle, 1.0 - exp(-12.0 * delta))
	var now := Vector2(velocity.x, velocity.z).length()
	var wanted := "Idle"
	if now > (walk_speed + run_speed) / 2.0:
		wanted = "Run"
	elif now > 0.3:
		wanted = "Walk"
	if pictures.current_animation != wanted:
		pictures.play(wanted, 0.2)


# The arrow keys, a gamepad, and W A S D on every keyboard.
func walk_keys() -> Vector2:
	var keys := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	keys.x += float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	keys.y += float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	return keys.limit_length()
