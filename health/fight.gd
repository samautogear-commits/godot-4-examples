extends Node
# Space hits the robot, H hits you, J heals you.

@export var robot_bar: HealthBar
@export var my_bar: HealthBar


func _ready() -> void:
	var player: AnimationPlayer = robot_bar.follow.get_node("AnimationPlayer")
	player.get_animation("Idle").loop_mode = Animation.LOOP_LINEAR
	player.play("Idle")
	robot_bar.died.connect(func() -> void: robot_bar.follow.hide())


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	match (event as InputEventKey).keycode:
		KEY_SPACE:
			robot_bar.damage(20)
		KEY_H:
			my_bar.damage(15)
		KEY_J:
			my_bar.heal(25)
