extends CharacterBody3D
# An enemy that sees the player, runs after them around walls, looks where they were last, and goes home.

signal saw_player
signal caught_player

@export var player: Node3D
@export var walk_speed := 1.4
@export var run_speed := 3.2
@export var see_far := 9.0  # in meters
@export var see_wide := 110.0  # in degrees, from the left edge to the right edge
@export var catch_far := 1.1
@export var eyes := 1.5  # how high the eyes are

enum { WAIT, FOLLOW, LOOK, GO_HOME }

var state := WAIT
var home: Vector3
var home_turn: float
var looking := 0.0

@onready var way: NavigationAgent3D = $NavigationAgent3D
@onready var pictures: AnimationPlayer = $Model/AnimationPlayer


func _ready() -> void:
	home = global_position
	home_turn = rotation.y
	wall_min_slide_angle = 0.0  # slide along walls, never stop at them
	for animation: String in ["Idle", "Walk", "Run"]:
		pictures.get_animation(animation).loop_mode = Animation.LOOP_LINEAR
	pictures.play("Idle")


func _physics_process(delta: float) -> void:
	if sees_player():
		if state != FOLLOW:
			saw_player.emit()
		state = FOLLOW
		way.target_position = player.global_position

	match state:
		WAIT:
			rotation.y = rotate_toward(rotation.y, home_turn, 3.0 * delta)
			go(0.0, delta)
		FOLLOW:
			if global_position.distance_to(player.global_position) < catch_far:
				caught_player.emit()
				state = GO_HOME
				way.target_position = home
			elif way.is_navigation_finished():  # the player is gone from here
				state = LOOK
				looking = 3.0
			go(run_speed, delta)
		LOOK:
			looking -= delta
			rotation.y += delta * 2.0
			go(0.0, delta)
			if looking < 0.0:
				state = GO_HOME
				way.target_position = home
		GO_HOME:
			go(walk_speed, delta)
			if way.is_navigation_finished():
				state = WAIT


func go(speed: float, delta: float) -> void:
	var direction := Vector3.ZERO
	if speed > 0.0 and not way.is_navigation_finished():
		direction = way.get_next_path_position() - global_position
		direction.y = 0.0
		direction = direction.normalized()
		if direction != Vector3.ZERO:
			rotation.y = rotate_toward(rotation.y, atan2(direction.x, direction.z), 8.0 * delta)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	velocity.y -= 9.8 * delta
	move_and_slide()

	var wanted := "Idle"
	if direction != Vector3.ZERO:
		wanted = "Run" if speed == run_speed else "Walk"
	if pictures.current_animation != wanted:
		pictures.play(wanted, 0.2)


func sees_player() -> bool:
	var from := global_position + Vector3.UP * eyes
	var to := player.global_position + Vector3.UP * eyes
	if from.distance_to(to) > see_far:
		return false
	# The models look along +Z. For models that look along -Z, take -global_basis.z.
	var side := rad_to_deg(global_basis.z.angle_to(to - from))
	if state != FOLLOW and side > see_wide / 2.0:
		return false
	# A ray from eye to eye. If it hits a wall first, the enemy sees nothing.
	var ray := PhysicsRayQueryParameters3D.create(from, to)
	ray.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.is_empty() or hit.collider == player
