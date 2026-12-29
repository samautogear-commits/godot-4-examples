extends Node3D
# Walk with the arrow keys. Hide behind a wall, and the robot loses you.

@onready var player: CharacterBody3D = $Player
@onready var steps: AnimationPlayer = $Player/Model/AnimationPlayer
@onready var enemy := $Robot
@onready var words: Label = $Screen/Words

var start: Vector3


func _ready() -> void:
	start = player.global_position
	$Ground.bake_navigation_mesh(false)  # finds out where one can walk
	for animation: String in ["Idle", "Run"]:
		steps.get_animation(animation).loop_mode = Animation.LOOP_LINEAR
	enemy.saw_player.connect(func() -> void: words.text = "It sees you. Run!")
	enemy.caught_player.connect(caught)


func _physics_process(delta: float) -> void:
	var keys := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	player.velocity = Vector3(keys.x * 3.6, player.velocity.y - 9.8 * delta, keys.y * 3.6)
	player.move_and_slide()
	if keys != Vector2.ZERO:
		player.rotation.y = lerp_angle(player.rotation.y, atan2(keys.x, keys.y), 10.0 * delta)
	steps.play("Run" if keys != Vector2.ZERO else "Idle", 0.2)
	if enemy.state == enemy.GO_HOME and words.text == "It sees you. Run!":
		words.text = "It lost you."


func caught() -> void:
	words.text = "Caught!"
	player.global_position = start
