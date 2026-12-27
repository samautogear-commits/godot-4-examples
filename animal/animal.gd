extends Node3D

@onready var player: AnimationPlayer = $Fox/AnimationPlayer

func _ready() -> void:
	for animation in ["Idle", "Walk", "Run"]:
		player.get_animation(animation).loop_mode = Animation.LOOP_LINEAR
	player.play("Idle")

func _process(_delta: float) -> void:
	var wanted := "Idle"
	if Input.is_action_pressed("ui_up"):
		wanted = "Run" if Input.is_key_pressed(KEY_SHIFT) else "Walk"
	if player.current_animation != wanted:
		player.play(wanted, 0.2)
